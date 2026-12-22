"""Check each exposure before encoding, then check the exported movie.

Run from the repository root with Python 3, ffmpeg and ffprobe. File names
match the output of Tools/simulator.sh --portrait. No generated inbetweens.
"""
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile


def inspect(source, audit):
    width, height = 466, 215
    length = width * height * 3
    light = bytes(int(i > 72) for i in range(256))
    distinct, margins = set(), []
    cmd = ['ffmpeg', '-v', 'error', *source, '-vf', f'scale={width}:{height}',
           '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-']
    with subprocess.Popen(cmd, stdout=subprocess.PIPE) as decoder, audit.open('w') as stream:
        writer = csv.writer(stream, lineterminator='\n')
        writer.writerow(['frame', 'activeChannels', 'top', 'bottom', 'left', 'right'])
        while True:
            frame = decoder.stdout.read(length)
            if not frame:
                break
            if len(frame) != length:
                raise ValueError('Truncated frame')
            distinct.add(hashlib.sha256(frame).digest())
            mask = frame.translate(light)
            active = mask.count(1)
            if active < 1000:
                raise ValueError(f'No visible organism in frame {len(margins)}')
            top = mask.find(1) // (3 * width)
            bottom = height - 1 - mask.rfind(1) // (3 * width)
            rows = [mask[i:i + 3 * width] for i in range(0, length, 3 * width)]
            left = min(row.find(1) // 3 for row in rows if 1 in row)
            right = width - 1 - max(row.rfind(1) // 3 for row in rows)
            writer.writerow([len(margins), active, top, bottom, left, right])
            margins.append(min(top, bottom, left, right))
        if decoder.wait() != 0:
            raise ValueError('Decoder failed')
    print(audit.name, len(margins), 'frames,', len(distinct), 'distinct,',
          sum(m < 1 for m in margins), 'on the edge, minimum margin', min(margins))
    if len(margins) != 352 or len(distinct) != 352 or min(margins) < 4:
        raise ValueError('Incomplete sequence, repeated frame or insufficient clearance')


def export(folder, out):
    data = (folder / 'poses.csv').read_text()
    rows = list(csv.DictReader(data.splitlines()))
    if len(rows) != 352:
        raise ValueError('Wrong number of poses')
    for i, row in enumerate(rows):
        rank = min(9, i // 32)
        if (int(row['frame']), int(row['rank']), int(row['stage'])) != (
                i, rank, sum(rank >= n for n in (1, 5, 9))):
            raise ValueError(f'Unexpected stage in frame {i}')
    out.mkdir(parents=True, exist_ok=True)
    source = ['-framerate', '16', '-start_number', '0', '-i', str(folder / '%04d.jpg')]
    inspect(source, out / 'exposures.csv')
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        movie = Path(tmp) / 'Portrait.mp4'
        subprocess.run(['ffmpeg', '-v', 'error', *source, '-vf', 'scale=1920:886:flags=lanczos,setsar=1',
                        '-c:v', 'libx264', '-threads', '4', '-crf', '16', '-pix_fmt', 'yuv420p',
                        '-movflags', '+faststart', '-an', str(movie)], check=True)
        info = json.loads(subprocess.check_output([
            'ffprobe', '-v', 'error', '-show_streams', '-of', 'json', str(movie)]))['streams'][0]
        if info['codec_name'] != 'h264' or float(info['duration']) != 22:
            raise ValueError('Unexpected movie format')
        inspect(['-i', str(movie)], out / 'playback.csv')
        movie.replace(out / movie.name)
    (out / 'poses.csv').write_text(data)
    (out / 'Portrait.jpg').write_bytes((folder / '0318.jpg').read_bytes())


if __name__ == '__main__':
    export(Path(sys.argv[1]), Path(sys.argv[2]))

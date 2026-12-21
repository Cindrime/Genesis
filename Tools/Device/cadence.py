"""Read local Genesis cadence exports. Never infer GPU FPS from display-link signals."""
import argparse
from pathlib import Path
import re
import sys

bucket = r'(≥1 s|<1 ms|[1-9][0-9]{0,2} ms)'
times = re.compile(f'p50 {bucket} · p95 {bucket} · p99 {bucket}')
summary = re.compile(r'Oltre (\d+) ms · (\d+) ritard[oi] su (\d+) intervall[oi] \((\d+),(\d{2})%\)')


def require(ok, message):
    if not ok:
        raise ValueError(message)


def rank(text):
    if text == '<1 ms':
        return 0
    return 1000 if text == '≥1 s' else int(text.split()[0])


def profile(section, hz):
    label = f'{hz} Hz · '
    require(section.startswith(label), f'Profilo atteso {hz} Hz')
    if section == label + 'nessun campione':
        return 0
    rows = section[len(label):].splitlines()
    require(len(rows) == 3, 'Scheda incompleta')
    duration = re.fullmatch(r'(?:meno di 1 s|(\d+) min (\d+) s)( · sessione breve)?', rows[0])
    require(duration is not None, 'Durata illeggibile')
    minutes, seconds, short = duration.groups()
    seconds = int(seconds or 0)
    require(seconds < 60, 'Secondi fuori intervallo')
    elapsed = 60 * int(minutes or 0) + seconds
    require(bool(short) == (elapsed < 600), 'Durata e indicatore di sessione breve discordanti')
    percentiles = times.fullmatch(rows[1])
    require(percentiles is not None, 'Percentili incompleti')
    values = list(map(rank, percentiles.groups()))
    require(sorted(values) == values, 'Percentili fuori ordine')
    counts = summary.fullmatch(rows[2])
    require(counts is not None, 'Riga dei ritardi incompleta')
    threshold, late, n, whole, cents = map(int, counts.groups())
    require(threshold == 1500 // hz, 'Soglia inattesa')
    require(n > 0 and 0 <= late <= n, 'Conteggi incompatibili')
    require(2 * abs((100 * whole + cents) * n - 10000 * late) <= n,
            'Percentuale discordante dai conteggi')
    # A bin sitting on the threshold may contain both on-time and late signals.
    for k, value in zip([50, 95, 99], values):
        position = (n * k + 99) // 100
        require(value <= threshold if position <= n - late else value >= threshold,
                'Percentili discordanti dai ritardi')
    require(late * threshold < (elapsed + 1) * 1000, 'Durata insufficiente per i ritardi')
    print(f'{hz} Hz · {rows[0]} · {rows[1]} · {late}/{n} ritardi')
    return elapsed


def read(text):
    blocks = text.strip().split('\n\n')
    require(len(blocks) == 4 and blocks[0].startswith('GENESIS · Cadenza della sessione\n')
            and 'Instruments' in blocks[3], 'Rapporto incompleto o versione inattesa')
    return {hz: profile(block, hz) for hz, block in zip((60, 30), blocks[1:3])}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('reports', nargs='+', type=Path)
    maxima = {60: 0, 30: 0}
    for i, file in enumerate(parser.parse_args().reports, 1):
        try:
            print(f'Rapporto {i}')
            for hz, seconds in read(file.read_text(encoding='utf-8-sig')).items():
                maxima[hz] = max(maxima[hz], seconds)
        except (ValueError, OSError) as exc:
            print(f'Rapporto {i} non leggibile. {exc}', file=sys.stderr)
            return 2
    missing = [str(hz) for hz, seconds in maxima.items() if seconds < 600]
    if missing:
        print('Mancano dieci minuti nello stesso rapporto per ' + ' e '.join(missing) + ' Hz.')
        return 1
    print('Durate minime presenti. Prestazioni GPU e provenienza fisica da verificare a parte.')
    return 0


if __name__ == '__main__':
    sys.exit(main())

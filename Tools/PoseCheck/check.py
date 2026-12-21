"""Binary differential test for Swift creature pose buffers. No external packages."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from contextlib import ExitStack
from pathlib import Path
import shutil
import struct
import subprocess as sp
import tempfile
import time

TOOL = Path(__file__).resolve().parent
REPO = TOOL.parents[1]
FIELDS = ("p.x", "p.y", "p.z", "n.x", "n.y", "n.z", "uv.x", "uv.y")


def build(folder, revision):
    folder.mkdir()
    if revision:
        commit = sp.check_output(
            ["git", "rev-parse", "--verify", "--end-of-options", revision+"^{commit}"],
            cwd=REPO, text=True).strip()
        archive = sp.check_output(["git", "archive", commit, "Core"], cwd=REPO)
        sp.run(["tar", "-xf", "-"], cwd=folder, input=archive, check=True)
    else:
        shutil.copytree(REPO / "Core", folder / "Core")
    executable = folder / "emit"
    sp.run(["swiftc", "-O", "-whole-module-optimization",
            *sorted((folder / "Core").glob("*.swift")), TOOL / "main.swift",
            "-o", executable], check=True)
    return executable


class Difference(Exception):
    pass


def compare(name, count, base, other):
    if base == other:
        return
    if len(base) != len(other):
        raise Difference(f"{name}: payload lengths {len(base)} and {len(other)}")
    word = next(i for i, (a, b) in enumerate(zip(base, other)) if a != b) // 4
    if word < count * 8:
        field = f"vertices[{word // 8}].{FIELDS[word % 8]}"
    else:
        field = f"indices[{word - count * 8}]"
    a, b = [struct.unpack_from("<I", data, 4*word)[0] for data in (base, other)]
    raise Difference(f"{name}: {field} 0x{a:08x} != 0x{b:08x}")


def negative_controls(count, data):
    # Flip only the low bit of each channel, including an index. No epsilon.
    for word in [*range(8), count * 8]:
        changed = bytearray(data)
        changed[word * 4] ^= 1
        try:
            compare("negative control", count, data, bytes(changed))
        except Difference:
            continue
        raise RuntimeError(f"Missed corruption in word {word}")


def stop(p):
    if p.poll() is None:
        p.kill()
    p.wait()
    p.stdout.close()


def check(reference, candidate):
    # Keep one frame from each process in memory. Running the reference in two
    # separate processes also covers accidental dependence on randomized hashing.
    with ExitStack() as cleanup:
        jobs = []
        for executable in [reference, reference, candidate]:
            p = sp.Popen([executable], stdout=sp.PIPE)
            cleanup.callback(stop, p)
            jobs.append(p)
        records = meshes = vertices = indices = 0
        while True:
            headers = [p.stdout.readline(1024) for p in jobs]
            if not any(headers):
                break
            if len(set(headers)) != 1:
                raise Difference(f"Different records at {records}: {headers!r}")
            name, n, k = headers[0].decode().strip().rsplit(" ", 2)
            n, k = int(n), int(k)
            size = 4 * (n * len(FIELDS) + k)
            data = [p.stdout.read(size) for p in jobs]
            if any(len(payload) != size for payload in data):
                raise Difference(f"Incomplete frame {name}")
            compare(f"reference repeat {name}", n, data[0], data[1])
            if not records:
                negative_controls(n, data[0])
            compare(f"candidate {name}", n, data[0], data[2])
            records += 1
            meshes += int(k > 0)
            vertices += n
            indices += k
        for p in jobs:
            if p.wait() != 0:
                raise RuntimeError(f"Sampler failed: {p.args}")
        if (meshes, records) != (90, 90 * 29):
            raise RuntimeError(f"Incomplete matrix: {meshes} meshes, {records} records")
        print(f"PASS reference repeat + candidate: {meshes} meshes, {records} records, "
              f"{vertices} sampled vertices, {indices} indices, {vertices * 8} float words")
        print("PASS detected 9 independent one-bit changes (p, n, uv, index)")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", default="155202c", help="reference Git revision")
    parser.add_argument("--candidate", help="candidate Git revision; default: working tree Core")
    args = parser.parse_args()
    start = time.monotonic()
    with tempfile.TemporaryDirectory() as work:
        print(f"Reference: {args.baseline}; candidate: {args.candidate or 'working tree'}",
              flush=True)
        with ThreadPoolExecutor(2) as pool:
            first = pool.submit(build, Path(work) / "reference", args.baseline)
            second = pool.submit(build, Path(work) / "candidate", args.candidate)
            base, trial = first.result(), second.result()
        built = time.monotonic()
        try:
            check(base, trial)
        except Difference as error:
            raise SystemExit(f"FAIL {error}") from error
        print(f"Compilation: {built-start:.2f} s, comparison: {time.monotonic()-built:.2f} s")


if __name__ == "__main__":
    main()

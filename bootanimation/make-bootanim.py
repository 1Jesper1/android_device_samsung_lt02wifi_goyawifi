#!/usr/bin/env python3
"""Make lighter boot animations from LineageOS's 60 fps zip.

Usage: make-bootanim.py <source.zip> <outdir>
Writes p60.zip, p30.zip, p20.zip and p10.zip: every 1st/2nd/3rd/6th frame at 60/30/20/10 fps
(same speed on screen), with part1 and part2 interruptible ('p' instead of 'c').
"""
import os
import sys
import zipfile

src, outdir = sys.argv[1], sys.argv[2]
os.makedirs(outdir, exist_ok=True)
with zipfile.ZipFile(src) as z:
    names = z.namelist()
    desc = z.read("desc.txt").decode().splitlines()
    width, height, fps = desc[0].split()[:3]
    assert fps == "60", "expected a 60 fps source"
    for step in (1, 2, 3, 6):
        new_fps = 60 // step
        lines = [f"{width} {height} {new_fps}"]
        for line in desc[1:]:
            fields = line.split()
            if fields and fields[-1] in ("part1", "part2"):
                fields[0] = "p"
            lines.append(" ".join(fields))
        keep = []
        for part in sorted({n.split("/")[0] for n in names if "/" in n}):
            frames = sorted(n for n in names if n.startswith(part + "/") and n.endswith(".png"))
            keep += frames[::step]
        out = os.path.join(outdir, f"p{new_fps}.zip")
        # bootanimation needs stored (uncompressed) entries
        with zipfile.ZipFile(out, "w", zipfile.ZIP_STORED) as o:
            o.writestr("desc.txt", "\n".join(lines) + "\n")
            for name in keep:
                o.writestr(name, z.read(name))
        print(out, len(keep), "frames;", "; ".join(lines))

    # Very low rates look broken with the smooth frames, so these two are made
    # from the loop (three rings turning) only:
    #   tick2: quarter-turn steps, 2 redraws a second
    #   still: one picture, redrawn once a minute (pause is counted in frames)
    loop = sorted(n for n in names if n.startswith("part1/") and n.endswith(".png"))
    quarters = [loop[i * len(loop) // 4] for i in range(4)]
    for name, fps, pause, frames in (("tick2", 2, 0, quarters), ("still", 10, 600, loop[:1])):
        desc_text = f"{width} {height} {fps}\np 0 {pause} part1\n"
        out = os.path.join(outdir, f"{name}.zip")
        with zipfile.ZipFile(out, "w", zipfile.ZIP_STORED) as o:
            o.writestr("desc.txt", desc_text)
            for frame in frames:
                o.writestr(frame, z.read(frame))
        print(out, len(frames), "frames;", desc_text.replace("\n", "; "))

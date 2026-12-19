# Turn every wall outline in data/alley_map.gd into a plain box (the smallest
# rotated rectangle that covers the old outline). Flat sides make ricochets
# predictable. The art is not touched, only the hitboxes.
# Usage: python blocky.py [path/to/alley_map.gd]
import math, re, sys, os

def hull(pts):
    pts = sorted(set(pts))
    if len(pts) < 3: return pts
    cr = lambda o, a, b: (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cr(up[-2], up[-1], p) <= 0: up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]

def box(pts, snap_deg=3.0):
    """Smallest-area rectangle around pts. Angles within snap_deg of the
    grid are snapped flat so near-straight props get straight boxes."""
    h = hull(pts)
    best = None
    angs = set()
    for i in range(len(h)):
        a, b = h[i], h[(i+1) % len(h)]
        angs.add(math.atan2(b[1]-a[1], b[0]-a[0]) % (math.pi/2))
    for t in angs:
        c, s = math.cos(t), math.sin(t)
        us = [x*c + y*s for x, y in h]; vs = [-x*s + y*c for x, y in h]
        area = (max(us)-min(us)) * (max(vs)-min(vs))
        if best is None or area < best[0]: best = (area, t)
    t = best[1]
    d = math.degrees(t)
    if d < snap_deg or d > 90 - snap_deg: t = 0.0
    c, s = math.cos(t), math.sin(t)
    us = [x*c + y*s for x, y in h]; vs = [-x*s + y*c for x, y in h]
    u0, u1, v0, v1 = min(us), max(us), min(vs), max(vs)
    corners = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
    return [(u*c - v*s, u*s + v*c) for u, v in corners]

def main(path):
    src = open(path).read()
    start = src.index('const WALLS := [')
    end = src.index('\n]', start)
    block = src[start:end]
    def repl(m):
        pts = [(float(x), float(y)) for x, y in re.findall(r'Vector2\(([-\d.]+), ([-\d.]+)\)', m.group(0))]
        b = box(pts)
        return m.group(1) + '[' + ', '.join('Vector2(%.1f, %.1f)' % p for p in b) + ']'
    new = re.sub(r'(\t(?:PackedVector2Array\()?)\[(?:Vector2\([^)]*\)(?:, )?)+\]', repl, block)
    src = src[:start] + new + src[end:]
    src = src.replace('one convex outline per obstacle.', 'one box (rotated rectangle) per obstacle, see tools/blocky.py.')
    open(path, 'w').write(src)

if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__))
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, '..', 'data', 'alley_map.gd'))

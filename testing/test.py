import math


def chunk_idx_to_chunk_coord(idx:int):
    if idx ==0:
        return 0,0

    ring_idx = math.ceil((math.sqrt(idx+1)-1)/2)

    max_idx = (2*ring_idx+1)**2 - 1
    offset = max_idx - idx
    side = offset // (2**ring_idx)
    pos = offset % (2 * ring_idx)

    if side == 0:
        cx, cy = ring_idx - pos, -ring_idx
    elif side == 1:
        cx, cy = -ring_idx, -ring_idx + pos
    elif side == 2:
        cx, cy = -ring_idx + pos, ring_idx
    else:
        cx, cy = ring_idx, ring_idx - pos


    return cx, cy

for i in range(40):
    coords = chunk_idx_to_chunk_coord(i)
    print(f'{i} - ({coords[0]},{coords[1]})')
import math

def chunk_idx_to_chunk_coord(idx:int):
    cx = int(math.sqrt(idx))
    cy = 0
    if cx%2 == 0:
        cx *= -1
        cy = (idx - cx**2) + cx
    else:
        cy = (idx -cx**2) - cx

    return cx, cy

for i in range(40):
    coords = chunk_idx_to_chunk_coord(i)
    print(f'{i} - ({coords[0]},{coords[1]})')
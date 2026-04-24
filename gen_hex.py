import random

Q = 3329
N = 256
ZETA = 17


def bitrev7(x: int) -> int:
    r = 0
    for i in range(7):
        if (x >> i) & 1:
            r |= 1 << (6 - i)
    return r


def write_hex(path: str, values):
    with open(path, "w", encoding="utf-8") as f:
        for v in values:
            f.write(f"{int(v) & 0xFFF:03X}\n")


def gen_tables():
    zetas = [pow(ZETA, bitrev7(k), Q) for k in range(128)]
    zetas_inv = [pow(z, Q - 2, Q) for z in zetas]
    twiddles = [pow(ZETA, 2 * bitrev7(i) + 1, Q) for i in range(128)]
    return zetas, zetas_inv, twiddles


def poly_mul_ref(f, g):
    # Negacyclic mod (x^256 + 1)
    h = [0] * N
    for i in range(N):
        fi = f[i]
        for j in range(N):
            prod = (fi * g[j]) % Q
            idx = i + j
            if idx < N:
                h[idx] = (h[idx] + prod) % Q
            else:
                h[idx - N] = (h[idx - N] - prod) % Q
    return h


def main():
    zetas, zetas_inv, twiddles = gen_tables()

    # Deterministic "random" vectors (Python MT seed)
    rng = random.Random(42)
    f = [rng.randrange(Q) for _ in range(N)]
    g = [rng.randrange(Q) for _ in range(N)]
    h = poly_mul_ref(f, g)

    write_hex("zeta_table.hex", zetas)
    write_hex("zeta_inv_table.hex", zetas_inv)
    write_hex("twiddle_table.hex", twiddles)

    write_hex("f_input.hex", f)
    write_hex("g_input.hex", g)
    write_hex("h_expected.hex", h)

    print("Wrote: f_input.hex g_input.hex h_expected.hex")
    print("Wrote: zeta_table.hex zeta_inv_table.hex twiddle_table.hex")


if __name__ == "__main__":
    main()

"""Check a WMM2025 declination implementation against NOAA's test file."""
import math
import os

NMAX = 12
A_REF = 6371.2
WGS84_A = 6378.137
WGS84_F = 1.0 / 298.257223563
WGS84_E2 = WGS84_F * (2.0 - WGS84_F)


def zeros():
    return [[0.0] * (NMAX + 1) for _ in range(NMAX + 1)]


def read_cof(path):
    g, h, gd, hd = zeros(), zeros(), zeros(), zeros()
    lines = open(path, encoding="ascii").read().splitlines()
    epoch = float(lines[0].split()[0])
    for line in lines[1:]:
        p = line.split()
        if len(p) < 6 or p[0].startswith("9999"):
            continue
        n, m = int(p[0]), int(p[1])
        g[n][m], h[n][m], gd[n][m], hd[n][m] = map(float, p[2:6])
    return epoch, g, h, gd, hd


def geodetic_to_geocentric(lat_deg, h_km):
    phi = math.radians(lat_deg)
    s, c = math.sin(phi), math.cos(phi)
    n = WGS84_A / math.sqrt(1.0 - WGS84_E2 * s * s)
    x = (n + h_km) * c
    z = (n * (1.0 - WGS84_E2) + h_km) * s
    phic = math.atan2(z, x)
    return math.hypot(x, z), phic, phi - phic


def legendre(theta):
    ct, st = math.cos(theta), math.sin(theta)
    P, D = zeros(), zeros()
    P[0][0] = 1.0
    P[1][0] = ct
    D[1][0] = -st
    P[1][1] = st
    D[1][1] = ct
    for n in range(2, NMAX + 1):
        k = math.sqrt((2.0 * n - 1.0) / (2.0 * n))
        P[n][n] = k * st * P[n - 1][n - 1]
        D[n][n] = k * (ct * P[n - 1][n - 1] + st * D[n - 1][n - 1])
        for m in range(n):
            a2 = math.sqrt((n - 1.0) ** 2 - m * m) if n - 1 >= m else 0.0
            den = math.sqrt(n * n - m * m)
            p2 = P[n - 2][m] if n - 2 >= m else 0.0
            d2 = D[n - 2][m] if n - 2 >= m else 0.0
            P[n][m] = ((2.0 * n - 1.0) * ct * P[n - 1][m] - a2 * p2) / den
            D[n][m] = ((2.0 * n - 1.0) * (ct * D[n - 1][m] - st * P[n - 1][m]) - a2 * d2) / den
    return P, D, st


def field(g, h, lat, lon, hkm):
    r, phic, delta = geodetic_to_geocentric(lat, hkm)
    theta = math.pi / 2.0 - phic
    P, D, st = legendre(theta)
    rr = [(A_REF / r) ** (n + 2) for n in range(NMAX + 1)]
    lam = math.radians(lon)
    cosm = [math.cos(m * lam) for m in range(NMAX + 1)]
    sinm = [math.sin(m * lam) for m in range(NMAX + 1)]
    br = bt = bp = 0.0
    for m in range(NMAX + 1):
        c, s = cosm[m], sinm[m]
        gr = hr = gt = ht = gp = hp = 0.0
        for n in range(max(1, m), NMAX + 1):
            f = rr[n]
            gr += (n + 1) * f * g[n][m] * P[n][m]
            hr += (n + 1) * f * h[n][m] * P[n][m]
            gt += f * g[n][m] * D[n][m]
            ht += f * h[n][m] * D[n][m]
            gp += f * g[n][m] * P[n][m]
            hp += f * h[n][m] * P[n][m]
        br += gr * c + hr * s
        bt -= gt * c + ht * s
        bp += m * (gp * s - hp * c)
    if abs(st) > 1e-8:
        bp /= st
    else:
        bp = 0.0
    xc, zc = -bt, -br
    cd, sd = math.cos(delta), math.sin(delta)
    x = xc * cd + zc * sd
    y = bp
    z = zc * cd - xc * sd
    return x, y, z


def main():
    base = os.environ["TEMP"] + r"\wmm2025"
    epoch, g, h, gd, hd = read_cof(os.path.join(base, "WMM.COF"))
    worst_d = 0.0
    worst_x = 0.0
    for line in open(os.path.join(base, "WMM2025_TEST_VALUES.txt"), encoding="ascii"):
        if line.startswith("#") or not line.strip():
            continue
        p = line.split()
        t, hkm, lat, lon = map(float, p[0:4])
        gg = [[g[i][j] + (t - epoch) * gd[i][j] for j in range(NMAX + 1)] for i in range(NMAX + 1)]
        hh = [[h[i][j] + (t - epoch) * hd[i][j] for j in range(NMAX + 1)] for i in range(NMAX + 1)]
        x, y, z = field(gg, hh, lat, lon, hkm)
        decl = math.degrees(math.atan2(y, x))
        ref_d = float(p[10])
        worst_d = max(worst_d, abs(decl - ref_d))
        worst_x = max(worst_x, abs(x - float(p[4])))
        print(f"lat {lat:6.1f} lon {lon:6.1f} h {hkm:5.1f} t {t}  D {decl:8.3f} ref {ref_d:8.2f}  dX {x - float(p[4]):8.3f}")
    print("worst declination error", worst_d)
    print("worst X error", worst_x)
    # Dearborn, 2026-12-05 ~ 2026.926
    gg = [[g[i][j] + (2026.926 - epoch) * gd[i][j] for j in range(NMAX + 1)] for i in range(NMAX + 1)]
    hh = [[h[i][j] + (2026.926 - epoch) * hd[i][j] for j in range(NMAX + 1)] for i in range(NMAX + 1)]
    x, y, z = field(gg, hh, 42.3223, -83.1763, 0)
    print("Dearborn declination", math.degrees(math.atan2(y, x)))


if __name__ == "__main__":
    main()

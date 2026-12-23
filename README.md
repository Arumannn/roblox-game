# roblox-game

Kode game Roblox. File game disusun dengan [Rojo](https://rojo.space) dan dikirim ke Roblox lewat GitHub Actions.

## Sekali saja
Di repo ini, **Settings → Secrets and variables → Actions**:

- Secret `ROBLOX_API_KEY`: API key dari Creator Dashboard, izin `universe` (publish) dan `universe-places` (write) untuk satu game ini.
- `ROBLOX_PLACE_ID` dan `ROBLOX_UNIVERSE_ID`, sebagai secret (atau variable).

## Kirim versi baru
**Actions → Kirim ke Roblox → Run workflow.** Setelah hijau, buka gamenya di HP; label di atas layar harus menunjukkan kode commit terbaru.

**Perhatian:** setiap kiriman mengganti seluruh isi place dengan isi repo ini. Objek yang dibuat langsung di Studio akan hilang.

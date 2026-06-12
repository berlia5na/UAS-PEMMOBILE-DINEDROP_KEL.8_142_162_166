<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 30px auto; background: #fff; border-radius: 8px; overflow: hidden; }
        .header { background: #8B1A1A; padding: 30px; text-align: center; }
        .header h1 { color: #fff; margin: 0; font-size: 24px; }
        .body { padding: 30px; }
        .kode { background: #f9f3e8; border: 2px dashed #8B1A1A; border-radius: 8px; padding: 15px; text-align: center; margin: 20px 0; }
        .kode h2 { color: #8B1A1A; margin: 0; font-size: 28px; letter-spacing: 3px; }
        .detail { background: #f9f9f9; border-radius: 8px; padding: 20px; margin: 20px 0; }
        .detail table { width: 100%; border-collapse: collapse; }
        .detail td { padding: 8px 0; border-bottom: 1px solid #eee; }
        .detail td:first-child { color: #666; width: 40%; }
        .detail td:last-child { font-weight: bold; color: #333; }
        .footer { background: #f4f4f4; padding: 20px; text-align: center; color: #999; font-size: 12px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🍽️ DineDrop</h1>
            <p style="color:#fff; margin:5px 0 0;">Reservasi Dikonfirmasi!</p>
        </div>

        <div class="body">
            <p>Halo, <strong>{{ $reservasi->customer->nama }}</strong>!</p>
            <p>Reservasi kamu telah berhasil dibuat. Berikut detail reservasimu:</p>

            <div class="kode">
                <p style="margin:0; color:#666; font-size:12px;">KODE RESERVASI</p>
                <h2>{{ $reservasi->kode_reservasi }}</h2>
            </div>

            <div class="detail">
                <table>
                    <tr>
                        <td>📅 Tanggal</td>
                        <td>{{ \Carbon\Carbon::parse($reservasi->tanggal)->translatedFormat('l, d F Y') }}</td>
                    </tr>
                    <tr>
                        <td>⏰ Waktu</td>
                        <td>{{ $reservasi->waktu_mulai }} - {{ $reservasi->waktu_selesai }} WIB</td>
                    </tr>
                    <tr>
                        <td>🪑 Meja</td>
                        <td>Meja {{ $reservasi->meja->nomor_meja }} ({{ ucfirst($reservasi->lokasi_meja) }})</td>
                    </tr>
                    <tr>
                        <td>👥 Jumlah Orang</td>
                        <td>{{ $reservasi->jumlah_orang }} orang</td>
                    </tr>
                    @if($reservasi->bundling)
                    <tr>
                        <td>🍱 Paket</td>
                        <td>{{ $reservasi->bundling->nama_paket }}</td>
                    </tr>
                    @endif
                    <tr>
                        <td>📋 Status</td>
                        <td><span style="color:#27ae60;">{{ ucfirst($reservasi->status) }}</span></td>
                    </tr>
                </table>
            </div>

            <p>Tunjukkan kode reservasi ini saat tiba di restoran. Sampai jumpa! 😊</p>
        </div>

        <div class="footer">
            <p>© {{ date('Y') }} DineDrop. Jika ada pertanyaan, hubungi kami.</p>
        </div>
    </div>
</body>
</html>
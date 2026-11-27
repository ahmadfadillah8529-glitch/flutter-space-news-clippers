import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/konsol_colors.dart';

/// Halaman 1: Menampilkan parameter telemetri real-time & pemindaian radar REASON
class TelemetryPage extends StatefulWidget {
  const TelemetryPage({super.key});

  @override
  State<TelemetryPage> createState() => _TelemetryPageState();
}

class _TelemetryPageState extends State<TelemetryPage>
    with SingleTickerProviderStateMixin {
  bool _isPaused = false;
  int _missionSeconds = 19;
  double _altitude = 25.4;
  double _velocity = 4.82;
  int _solarPower = 684;

  Timer? _timer;
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: KonsolColors.kotak,
              content: Text(
                'Pemindaian selesai: Anomali kantong air terdeteksi pada kedalaman 18 km.',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: KonsolColors.kuning,
                ),
              ),
            ),
          );
        }
      });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isPaused) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      setState(() {
        _missionSeconds = (_missionSeconds + 1) % 60;
        _altitude = 25.4 + math.sin(now * 0.001) * 0.2;
        _velocity = 4.82 + math.cos(now * 0.001) * 0.01;
        _solarPower = (684 + math.sin(now * 0.002) * 3).round();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _radarController.dispose();
    super.dispose();
  }

  void _triggerRadar() {
    if (_radarController.isAnimating) return;
    _radarController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final secStr = _missionSeconds.toString().padLeft(2, '0');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu Waktu Misi (MET)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'WAKTU MISI (MET)',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: KonsolColors.redup,
                  ),
                ),
                Text(
                  '06T : 142H : 08J : 41M : ${secStr}D',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: KonsolColors.kuning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kartu Status & Parameter Wahana
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'STATUS WAHANA ANTIKARAT',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: KonsolColors.kuning,
                      ),
                    ),
                    Text(
                      'SINYAL TERKUNCI',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: KonsolColors.hijau,
                      ),
                    ),
                  ],
                ),
                const Divider(color: KonsolColors.garis, height: 22),
                const Text(
                  'Pemetaan Kerak Es & Samudra Europa',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Wahana melintas rendah di atas retakan es kemerahan (lineae) untuk menembus lapisan es menggunakan gelombang radar frekuensi ganda.',
                  style: TextStyle(
                    fontSize: 13,
                    color: KonsolColors.redup,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),

                // Grid 2x2 Angka Telemetri
                Container(
                  decoration: BoxDecoration(
                    color: KonsolColors.dasar,
                    border: Border.all(color: KonsolColors.garis),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _metricBox(
                              'KETINGGIAN ES',
                              _altitude.toStringAsFixed(1).replaceAll('.', ','),
                              'km',
                            ),
                          ),
                          Container(
                              width: 1, height: 66, color: KonsolColors.garis),
                          Expanded(
                            child: _metricBox(
                              'KECEPATAN ORBIT',
                              _velocity.toStringAsFixed(2).replaceAll('.', ','),
                              'km/dtk',
                            ),
                          ),
                        ],
                      ),
                      Container(height: 1, color: KonsolColors.garis),
                      Row(
                        children: [
                          Expanded(
                            child: _metricBox(
                              'DAYA PANEL SURYA',
                              '$_solarPower',
                              'Watt',
                              valueColor: KonsolColors.hijau,
                            ),
                          ),
                          Container(
                              width: 1, height: 66, color: KonsolColors.garis),
                          Expanded(
                            child: _metricBox(
                              'SUHU PERMUKAAN',
                              '-171',
                              '°C',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Tombol Kontrol Radar & Jeda
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _triggerRadar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KonsolColors.kuning,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                        ),
                        icon: const Icon(Icons.graphic_eq, size: 18),
                        label: const Text(
                          'PANCARKAN RADAR REASON',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => setState(() => _isPaused = !_isPaused),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: KonsolColors.kotak,
                          border: Border.all(color: KonsolColors.garis),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(
                          _isPaused ? Icons.play_arrow : Icons.pause,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Penampang Lapisan Es Europa
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PENAMPANG RADAR // 9 MHZ & 60 MHZ',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: KonsolColors.kuning,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Struktur Lapisan Bawah Permukaan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB87D5E),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'LAPISAN ES PADAT',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '15 - 25 KM',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: _radarController,
                  builder: (context, _) {
                    return Container(
                      height: 62,
                      decoration: BoxDecoration(
                        color: const Color(0xFF162B3D),
                        border: Border.all(color: const Color(0xFF2C5270)),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Stack(
                        children: [
                          if (_radarController.isAnimating)
                            FractionallySizedBox(
                              widthFactor: _radarController.value,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: 2,
                                  color: KonsolColors.kuning,
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: const [
                                    Text(
                                      'SAMUDRA AIR CAIR GLOBAL',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      '60 - 150 KM',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                        color: KonsolColors.kuning,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'Volume air diperkirakan 2x samudra Bumi',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricBox(String label, String value, String unit,
      {Color valueColor = Colors.white}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              color: KonsolColors.redup,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$value ',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  ),
                ),
                TextSpan(
                  text: unit,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: KonsolColors.kuning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

void main() {
  runApp(const GoTuMitraApp());
}

class GoTuMitraApp extends StatelessWidget {
  const GoTuMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoTu Mitra',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          primary: const Color(0xFF0284C7),
          secondary: const Color(0xFF10B981),
          surface: const Color(0xFFF8FAFC),
        ),
        useMaterial3: true,
        fontFamily: 'Outfit',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          primary: const Color(0xFF0284C7),
          secondary: const Color(0xFF10B981),
          brightness: Brightness.dark,
          surface: const Color(0xFF0B0F19),
        ),
        useMaterial3: true,
        fontFamily: 'Outfit',
      ),
      home: const MitraDashboardPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MitraDashboardPage extends StatefulWidget {
  const MitraDashboardPage({super.key});

  @override
  State<MitraDashboardPage> createState() => _MitraDashboardPageState();
}

class _MitraDashboardPageState extends State<MitraDashboardPage> {
  bool _isOnline = true;
  double _earnings = 450000;
  Map<String, dynamic>? _activeJob;
  List<Map<String, dynamic>> _completedJobs = [];

  // Simulated Incoming Job request
  Map<String, dynamic>? _incomingRequest;

  @override
  void initState() {
    super.initState();
    // Simulate a job request incoming after 6 seconds if online
    _triggerIncomingRequest();
  }

  void _triggerIncomingRequest() {
    Future.delayed(const Duration(seconds: 8), () {
      if (!mounted) return;
      if (_isOnline && _activeJob == null && _incomingRequest == null) {
        setState(() {
          _incomingRequest = {
            'id': 'GT-923847',
            'subServiceName': 'Reparasi AC Dingin/Bocor',
            'price': 130000,
            'clientName': 'Bagus Fikri',
            'address': 'Jl. Merdeka No. 45, Jakarta Pusat',
          };
        });
        _showNotification('Order Baru Masuk!');
      }
    });
  }

  void _showNotification(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0284C7),
      ),
    );
  }

  void _acceptJob() {
    setState(() {
      _activeJob = {
        ..._incomingRequest!,
        'status': 'Menuju Lokasi',
      };
      _incomingRequest = null;
    });
    _showNotification('Pekerjaan Diterima!');
  }

  void _advanceJobStatus() {
    if (_activeJob == null) return;
    setState(() {
      if (_activeJob!['status'] == 'Menuju Lokasi') {
        _activeJob!['status'] = 'Sedang Bekerja';
        _showNotification('Anda telah sampai di lokasi pengerjaan.');
      } else if (_activeJob!['status'] == 'Sedang Bekerja') {
        _activeJob!['status'] = 'Selesai';
        _earnings += _activeJob!['price'];
        _completedJobs.insert(0, {
          'id': _activeJob!['id'],
          'subServiceName': _activeJob!['subServiceName'],
          'price': _activeJob!['price'],
        });
        _activeJob = null;
        _showNotification('Pekerjaan selesai! Saldo pendapatan ditambahkan.');
        // Trigger next incoming request in future
        _triggerIncomingRequest();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mitra GoTu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (_activeJob == null && _incomingRequest == null) {
                _triggerIncomingRequest();
              }
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Switch
            SwitchListTile(
              title: const Text('Status Penerimaan Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(
                _isOnline ? 'Online - Siap Terima Orderan' : 'Offline - Istirahat',
                style: TextStyle(color: _isOnline ? Colors.green : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
              ),
              value: _isOnline,
              activeColor: Colors.green,
              onChanged: (val) {
                setState(() {
                  _isOnline = val;
                  if (!_isOnline) {
                    _incomingRequest = null;
                  } else {
                    _triggerIncomingRequest();
                  }
                });
              },
            ),
            const Divider(),
            const SizedBox(height: 10),

            // Earnings Summary
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.monetization_on, color: Colors.green, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Pendapatan Saya', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(
                          'Rp ${_earnings.toInt()}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // POPUP: Incoming Job request
            if (_incomingRequest != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  border: Border.all(color: Colors.amber.shade300, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ORDER BARU MASUK!', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('Rp ${_incomingRequest!['price']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_incomingRequest!['subServiceName'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Klien: ${_incomingRequest!['clientName']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text('Alamat: ${_incomingRequest!['address']}', style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _acceptJob,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Terima Pekerjaan'),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Active Job Card Tracker
            if (_activeJob != null) ...[
              const Text('Pekerjaan Aktif', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_activeJob!['subServiceName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _activeJob!['status'],
                              style: const TextStyle(fontSize: 10, color: Color(0xFF0284C7), fontWeight: FontWeight.bold),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Klien: ${_activeJob!['clientName']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('Alamat: ${_activeJob!['address']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const Divider(),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.chat_bubble_outline, size: 16),
                              label: const Text('Chat Klien', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _advanceJobStatus,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0284C7),
                                foregroundColor: Colors.white,
                              ),
                              child: Text(
                                _activeJob!['status'] == 'Menuju Lokasi' ? 'Saya Sampai' : 'Kerjaan Selesai',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // History Completed
            const Text('Riwayat Pekerjaan Selesai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            if (_completedJobs.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.0),
                  child: Text('Belum ada pekerjaan selesai.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _completedJobs.length,
                itemBuilder: (context, index) {
                  final job = _completedJobs[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      title: Text(job['subServiceName'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Selesai • Klien: Bagus Fikri', style: TextStyle(fontSize: 11)),
                      trailing: Text('+Rp ${job['price']}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              )
          ],
        ),
      ),
    );
  }
}

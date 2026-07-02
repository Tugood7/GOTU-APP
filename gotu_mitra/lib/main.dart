import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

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
      home: const MitraAuthPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MitraAuthPage extends StatefulWidget {
  const MitraAuthPage({super.key});

  @override
  State<MitraAuthPage> createState() => _MitraAuthPageState();
}

class _MitraAuthPageState extends State<MitraAuthPage> {
  final _nameController = TextEditingController();
  String _selectedCategory = 'cleaning';
  bool _isLoading = false;

  final List<Map<String, String>> _categories = [
    {'id': 'cleaning', 'label': '🧹 Bersih-Bersih'},
    {'id': 'elektronik', 'label': '👨‍🔧 Servis Elektronik'},
    {'id': 'tukang', 'label': '🔨 Tukang Harian'},
    {'id': 'kendaraan', 'label': '🚗 Servis Kendaraan'},
  ];

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://192.168.32.58:3000/api/mitra/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'category': _selectedCategory,
          'isOnline': true,
        }),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MitraDashboardPage(
              mitraName: name,
              mitraCategory: _selectedCategory,
            ),
          ),
        );
      } else {
        throw Exception('Gagal mendaftar');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Koneksi database gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const Text(
                'Mitra GoTu',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0284C7),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Daftar atau masuk untuk menerima orderan sesuai keahlian Anda.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 40),
              const Text('Nama Lengkap', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Siti Aminah',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Kategori Keahlian', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem<String>(
                    value: cat['id'],
                    child: Text(cat['label']!),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedCategory = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Masuk / Daftar', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MitraDashboardPage extends StatefulWidget {
  final String mitraName;
  final String mitraCategory;

  const MitraDashboardPage({
    super.key,
    required this.mitraName,
    required this.mitraCategory,
  });

  @override
  State<MitraDashboardPage> createState() => _MitraDashboardPageState();
}

class _MitraDashboardPageState extends State<MitraDashboardPage> {
  static const String apiUrl = 'http://192.168.32.58:3000/api';

  bool _isOnline = true;
  double _earnings = 450000;
  Map<String, dynamic>? _activeJob;
  List<Map<String, dynamic>> _completedJobs = [];
  Map<String, dynamic>? _incomingRequest;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchData();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  String _getCategoryLabel(String category) {
    switch (category) {
      case 'cleaning':
        return 'Bersih-Bersih';
      case 'elektronik':
        return 'Servis Elektronik';
      case 'tukang':
        return 'Tukang Harian';
      case 'kendaraan':
        return 'Servis Kendaraan';
      default:
        return category;
    }
  }

  Future<void> _fetchData() async {
    try {
      final responseOrders = await http.get(Uri.parse('$apiUrl/orders'));
      final responseWallet = await http.get(Uri.parse('$apiUrl/wallet'));

      if (responseOrders.statusCode == 200 && responseWallet.statusCode == 200) {
        final List<dynamic> ordersData = json.decode(responseOrders.body);
        final Map<String, dynamic> walletData = json.decode(responseWallet.body);

        if (mounted) {
          setState(() {
            _earnings = (walletData['mitraEarnings'] as num).toDouble();

            _completedJobs = ordersData
                .where((o) => o['mitra'] == widget.mitraName && o['status'] == 'Selesai')
                .map((o) => Map<String, dynamic>.from(o))
                .toList();

            if (!_isOnline) {
              _incomingRequest = null;
              _activeJob = null;
              return;
            }

            final activeJobs = ordersData
                .where((o) =>
                    o['mitra'] == widget.mitraName &&
                    (o['status'] == 'Menuju Lokasi' || o['status'] == 'Sedang Bekerja'))
                .map((o) => Map<String, dynamic>.from(o))
                .toList();

            if (activeJobs.isNotEmpty) {
              _activeJob = activeJobs.first;
              _incomingRequest = null;
            } else {
              _activeJob = null;
              // Broadcast logic: look for order in "Mencari Mitra" matching Budi's category
              final incomingJobs = ordersData
                  .where((o) =>
                      o['status'] == 'Mencari Mitra' &&
                      o['category'] == widget.mitraCategory)
                  .map((o) => Map<String, dynamic>.from(o))
                  .toList();

              if (incomingJobs.isNotEmpty) {
                _incomingRequest = incomingJobs.first;
              } else {
                _incomingRequest = null;
              }
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching data in Mitra: $e');
    }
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

  Future<void> _acceptJob() async {
    if (_incomingRequest == null) return;
    final String jobId = _incomingRequest!['id'];

    try {
      final response = await http.patch(
        Uri.parse('$apiUrl/orders/$jobId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'status': 'Menuju Lokasi',
          'mitra': widget.mitraName,
        }),
      );

      if (response.statusCode == 200) {
        _showNotification('Pekerjaan Diterima!');
        _fetchData();
      }
    } catch (e) {
      _showNotification('Gagal menerima pekerjaan.');
    }
  }

  Future<void> _advanceJobStatus() async {
    if (_activeJob == null) return;
    final String jobId = _activeJob!['id'];
    final double price = (_activeJob!['price'] as num).toDouble();

    try {
      if (_activeJob!['status'] == 'Menuju Lokasi') {
        final response = await http.patch(
          Uri.parse('$apiUrl/orders/$jobId'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'status': 'Sedang Bekerja'}),
        );
        if (response.statusCode == 200) {
          _showNotification('Anda telah sampai di lokasi pengerjaan.');
          _fetchData();
        }
      } else if (_activeJob!['status'] == 'Sedang Bekerja') {
        final responseStatus = await http.patch(
          Uri.parse('$apiUrl/orders/$jobId'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'status': 'Selesai'}),
        );

        final responseWallet = await http.post(
          Uri.parse('$apiUrl/wallet/mitra/add'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'amount': price}),
        );

        if (responseStatus.statusCode == 200 && responseWallet.statusCode == 200) {
          _showNotification('Pekerjaan selesai! Saldo pendapatan ditambahkan.');
          setState(() {
            _activeJob = null;
          });
          _fetchData();
        }
      }
    } catch (e) {
      _showNotification('Gagal memperbarui status pengerjaan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mitra: ${widget.mitraName} (${_getCategoryLabel(widget.mitraCategory)})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchData,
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
                    _fetchData();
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
                      subtitle: Text('Selesai • Klien: ${job['clientName'] ?? "Pelanggan GoTu"}', style: const TextStyle(fontSize: 11)),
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

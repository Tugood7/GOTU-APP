import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

void main() {
  runApp(const GoTuAdminApp());
}

class GoTuAdminApp extends StatelessWidget {
  const GoTuAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoTu Admin',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: const Color(0xFF4F46E5),
          secondary: const Color(0xFF10B981),
          surface: const Color(0xFF0F172A),
        ),
        useMaterial3: true,
        fontFamily: 'Outfit',
      ),
      home: const AdminConsolePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AdminConsolePage extends StatefulWidget {
  const AdminConsolePage({super.key});

  @override
  State<AdminConsolePage> createState() => _AdminConsolePageState();
}

class _AdminConsolePageState extends State<AdminConsolePage> {
  static const String apiUrl = 'http://192.168.32.58:3000/api';

  double _customerBalance = 150000;
  double _totalVolume = 65000;
  final List<Map<String, dynamic>> _orders = [];
  final List<Map<String, dynamic>> _mitras = [];
  final List<Map<String, dynamic>> _complaints = [];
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

  Future<void> _fetchData() async {
    try {
      final responseOrders = await http.get(Uri.parse('$apiUrl/orders'));
      final responseWallet = await http.get(Uri.parse('$apiUrl/wallet'));
      final responseMitra = await http.get(Uri.parse('$apiUrl/mitra'));
      final responseComplaints = await http.get(Uri.parse('$apiUrl/complaints'));

      if (responseOrders.statusCode == 200 &&
          responseWallet.statusCode == 200 &&
          responseMitra.statusCode == 200 &&
          responseComplaints.statusCode == 200) {
        final List<dynamic> ordersData = json.decode(responseOrders.body);
        final Map<String, dynamic> walletData = json.decode(responseWallet.body);
        final List<dynamic> mitraData = json.decode(responseMitra.body);
        final List<dynamic> complaintsData = json.decode(responseComplaints.body);

        if (mounted) {
          setState(() {
            _orders.clear();
            for (var o in ordersData) {
              _orders.add(Map<String, dynamic>.from(o));
            }
            _customerBalance = (walletData['customerBalance'] as num).toDouble();

            _mitras.clear();
            for (var m in mitraData) {
              _mitras.add(Map<String, dynamic>.from(m));
            }

            _complaints.clear();
            for (var c in complaintsData) {
              _complaints.add(Map<String, dynamic>.from(c));
            }

            double volume = 0;
            for (var o in _orders) {
              if (o['status'] == 'Selesai') {
                volume += (o['total'] as num).toDouble();
              }
            }
            _totalVolume = volume;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching data: $e');
    }
  }

  Future<void> _resetSimulation() async {
    try {
      final response = await http.post(Uri.parse('$apiUrl/reset'));
      if (response.statusCode == 200) {
        _fetchData();
        _showSnackbar('Database simulasi dikosongkan!');
      }
    } catch (e) {
      _showSnackbar('Gagal melakukan reset.');
    }
  }

  Future<void> _giveCustomerVoucher() async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/wallet/customer/topup'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'amount': 100000}),
      );
      if (response.statusCode == 200) {
        _fetchData();
        _showSnackbar('Voucher Rp 100.000 dikirimkan ke Pelanggan.');
      }
    } catch (e) {
      _showSnackbar('Gagal mengirim voucher.');
    }
  }

  Future<void> _resolveComplaint(String complaintId) async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/complaints/$complaintId/resolve'),
      );
      if (response.statusCode == 200) {
        _fetchData();
        _showSnackbar('Komplain berhasil diselesaikan!');
      }
    } catch (e) {
      _showSnackbar('Gagal menyelesaikan komplain.');
    }
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF4F46E5),
      ),
    );
  }

  int _getCrossAxisCount(double width) {
    if (width > 900) return 4;
    if (width > 550) return 2;
    return 1;
  }

  double _getAspectRatio(double width) {
    if (width > 900) return 1.8;
    if (width > 600) return 2.2;
    if (width > 550) return 1.5; // Taller for 2 columns on small screens
    return 3.2; // Wide for 1 column on tiny screens
  }

  @override
  Widget build(BuildContext context) {
    final double commission = _totalVolume * 0.1;
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: Colors.white,
          title: Text(
            isMobile ? 'GoTu Admin' : 'GoTu Admin Console',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xFF4F46E5),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade400,
            tabs: const [
              Tab(icon: Icon(Icons.assignment), text: 'Pesanan'),
              Tab(icon: Icon(Icons.people), text: 'Mitra & User'),
              Tab(icon: Icon(Icons.warning), text: 'Komplain'),
            ],
          ),
          actions: [
            isMobile
                ? IconButton(
                    onPressed: _resetSimulation,
                    icon: const Icon(Icons.refresh, color: Colors.redAccent),
                    tooltip: 'Reset Simulasi',
                  )
                : ElevatedButton.icon(
                    onPressed: _resetSimulation,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reset Simulasi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
            const SizedBox(width: 16),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Pesanan & Transaksi
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Grid
                  GridView.count(
                    crossAxisCount: _getCrossAxisCount(width),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: _getAspectRatio(width),
                    children: [
                      _buildStatCard('TOTAL TRANSAKSI', 'Rp ${_totalVolume.toInt()}', Icons.trending_up, Colors.green),
                      _buildStatCard('KOMISI PLATFORM (10%)', 'Rp ${commission.toInt()}', Icons.wallet, Colors.indigo),
                      _buildStatCard('TOTAL PESANAN', '${_orders.length} Order', Icons.assignment, Colors.amber),
                      _buildStatCard('SALDO CUSTOMER', 'Rp ${_customerBalance.toInt()}', Icons.person, Colors.teal, action: _giveCustomerVoucher),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildOrdersSection(isMobile),
                ],
              ),
            ),

            // Tab 2: Mitra & User
            _buildUserManagementTab(isMobile),

            // Tab 3: Komplain
            _buildComplaintsTab(isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersSection(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monitoring Pesanan Layanan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          isMobile
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    return _buildOrderCard(_orders[index]);
                  },
                )
              : _buildDesktopTable(),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> o) {
    final bool isMencariMitra = o['status'] == 'Mencari Mitra';
    final Color statusColor = o['status'] == 'Selesai'
        ? Colors.green
        : (o['status'] == 'Mencari Mitra' ? Colors.amber : Colors.blue);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                o['id'],
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withOpacity(0.5)),
                ),
                child: Text(
                  o['status'],
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            o['subServiceName'],
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          Text(
            o['serviceName'],
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  o['address'],
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF334155), height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Teknisi', style: TextStyle(color: Colors.grey, fontSize: 10)),
                  const SizedBox(height: 2),
                  Text(
                     o['mitra'] ?? 'Belum Ada',
                     style: TextStyle(
                       color: o['mitra'] != null ? Colors.white : Colors.redAccent,
                       fontSize: 12,
                       fontWeight: FontWeight.bold,
                     ),
                  ),
                ],
              ),
              isMencariMitra
                  ? const Text(
                      'Menunggu Klaim',
                      style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
                    )
                  : Text(
                      'Rp ${o['total'].toInt()}',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTable() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(2.5),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(1.5),
        4: FlexColumnWidth(1.5),
      },
      children: [
        const TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF334155)))),
          children: [
            Padding(padding: EdgeInsets.all(12.0), child: Text('Order ID', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
            Padding(padding: EdgeInsets.all(12.0), child: Text('Layanan', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
            Padding(padding: EdgeInsets.all(12.0), child: Text('Teknisi', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
            Padding(padding: EdgeInsets.all(12.0), child: Text('Status', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
            Padding(padding: EdgeInsets.all(12.0), child: Text('Aksi', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
          ]
        ),
        ..._orders.map((o) {
          final bool isMencariMitra = o['status'] == 'Mencari Mitra';
          final Color statusColor = o['status'] == 'Selesai'
              ? Colors.green
              : (o['status'] == 'Mencari Mitra' ? Colors.amber : Colors.blue);

          return TableRow(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF1E293B)))),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
                child: Text(o['id'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
                child: Text(o['subServiceName'], style: const TextStyle(color: Colors.white)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
                child: Text(
                  o['mitra'] ?? 'Belum Ada',
                  style: TextStyle(
                    color: o['mitra'] != null ? Colors.white : Colors.redAccent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    o['status'],
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: isMencariMitra
                    ? const Center(
                        child: Text(
                          'Menunggu Klaim',
                          style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      )
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Text('-', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        ),
                      ),
              ),
            ],
          );
        })
      ],
    );
  }

  Widget _buildUserManagementTab(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manajemen Mitra & Pelanggan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          // Mitra Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daftar Mitra Terdaftar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                _mitras.isEmpty
                    ? const Text('Belum ada mitra terdaftar', style: TextStyle(color: Colors.grey))
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _mitras.length,
                        itemBuilder: (context, index) {
                          final m = _mitras[index];
                          final String categoryLabel = _getCategoryLabel(m['category']);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('👨‍🔧 ${m['name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              'Kategori: $categoryLabel • ${m['isOnline'] == true ? "Online" : "Offline"}',
                              style: TextStyle(color: m['isOnline'] == true ? Colors.green : Colors.grey, fontSize: 12),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Customer Section (Extract unique customer names from orders)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daftar Pelanggan Terdaftar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('👤 Bagus Fikri', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text('Status: ... • No HP: +62 812-3456-7890', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    )
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

  Widget _buildComplaintsTab(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manajemen Komplain Pelanggan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          _complaints.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Text('Tidak ada komplain masuk', style: TextStyle(color: Colors.grey)),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _complaints.length,
                  itemBuilder: (context, index) {
                    final c = _complaints[index];
                    final bool isPending = c['status'] == 'Belum Selesai';
                    return Card(
                      color: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFF334155)),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  c['id'],
                                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isPending ? Colors.red.withOpacity(0.15) : Colors.green.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    c['status'],
                                    style: TextStyle(
                                      color: isPending ? Colors.redAccent : Colors.green,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Order ID: ${c['orderId']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            Text('Klien: ${c['clientName']}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                            const SizedBox(height: 8),
                            Text(
                              'Masalah: "${c['issue']}"',
                              style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic, fontSize: 13),
                            ),
                            if (isPending) ...[
                              const SizedBox(height: 12),
                              const Divider(color: Color(0xFF334155)),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: () => _resolveComplaint(c['id']),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Selesaikan Komplain', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              )
                            ]
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String val, IconData icon, Color color, {VoidCallback? action}) {
    return Card(
      color: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 18),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    val,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (action != null)
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Colors.teal, size: 20),
                    onPressed: action,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


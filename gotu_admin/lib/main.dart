import 'package:flutter/material.dart';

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
  double _customerBalance = 150000;
  bool _isMitraOnline = true;
  double _totalVolume = 65000;

  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'GT-849302',
      'subServiceName': 'Cuci AC (1/2 - 2 PK)',
      'serviceName': 'Servis Elektronik',
      'address': 'Jl. Merdeka No. 45, Jakarta Pusat',
      'mitra': 'Budi Santoso',
      'price': 65000,
      'total': 67000,
      'status': 'Selesai',
    },
    {
      'id': 'GT-928471',
      'subServiceName': 'Reparasi AC Dingin/Bocor',
      'serviceName': 'Servis Elektronik',
      'address': 'Jl. Merdeka No. 45, Jakarta Pusat',
      'mitra': null,
      'price': 130000,
      'total': 132000,
      'status': 'Mencari Mitra',
    }
  ];

  void _resetSimulation() {
    setState(() {
      _customerBalance = 150000;
      _isMitraOnline = true;
      _totalVolume = 65000;
      _orders.clear();
      _orders.add({
        'id': 'GT-849302',
        'subServiceName': 'Cuci AC (1/2 - 2 PK)',
        'serviceName': 'Servis Elektronik',
        'address': 'Jl. Merdeka No. 45, Jakarta Pusat',
        'mitra': 'Budi Santoso',
        'price': 65000,
        'total': 67000,
        'status': 'Selesai',
      });
    });
    _showSnackbar('Database simulasi dikosongkan!');
  }

  void _giveCustomerVoucher() {
    setState(() {
      _customerBalance += 100000;
    });
    _showSnackbar('Voucher Rp 100.000 dikirimkan ke Pelanggan.');
  }

  void _assignTechnician(String orderId) {
    setState(() {
      for (var order in _orders) {
        if (order['id'] == orderId) {
          order['status'] = 'Menuju Lokasi';
          order['mitra'] = 'Budi Santoso';
        }
      }
    });
    _showSnackbar('Teknisi Budi Santoso berhasil ditugaskan ke orderan.');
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

  @override
  Widget build(BuildContext context) {
    final double commission = _totalVolume * 0.1;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: const Text('GoTu Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          ElevatedButton.icon(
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Grid
            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.8,
              children: [
                _buildStatCard('TOTAL TRANSAKSI', 'Rp ${_totalVolume.toInt()}', Icons.trending_up, Colors.green),
                _buildStatCard('KOMISI PLATFORM (10%)', 'Rp ${commission.toInt()}', Icons.wallet, Colors.indigo),
                _buildStatCard('TOTAL PESANAN', '${_orders.length} Order', Icons.assignment, Colors.amber),
                _buildStatCard('SALDO CUSTOMER', 'Rp ${_customerBalance.toInt()}', Icons.person, Colors.teal, action: _giveCustomerVoucher),
              ],
            ),
            const SizedBox(height: 30),

            // Main Content: Orders Table & Mitra Control
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Table
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Monitoring Pesanan Layanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 16),
                        Table(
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
                            ..._orders.map((o) => TableRow(
                              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF1E293B)))),
                              children: [
                                Padding(padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0), child: Text(o['id'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                Padding(padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0), child: Text(o['subServiceName'], style: const TextStyle(color: Colors.white))),
                                Padding(padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0), child: Text(o['mitra'] ?? 'Belum Ada', style: TextStyle(color: o['mitra'] != null ? Colors.white : Colors.red, fontWeight: FontWeight.w500))),
                                Padding(padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0), child: Text(o['status'], style: TextStyle(color: o['status'] == 'Selesai' ? Colors.green : Colors.amber, fontWeight: FontWeight.bold))),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: o['status'] == 'Mencari Mitra' 
                                    ? ElevatedButton(
                                        onPressed: () => _assignTechnician(o['id']),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.teal,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        ),
                                        child: const Text('Tunjuk', style: TextStyle(fontSize: 11)),
                                      )
                                    : const Padding(padding: EdgeInsets.all(6.0), child: Text('-', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
                                ),
                              ]
                            ))
                          ],
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                // Right Panel: Mitra list & help
                Expanded(
                  child: Column(
                    children: [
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
                            const Text('Daftar Teknisi (Mitra)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(height: 16),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('👨‍🔧 Budi Santoso', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                _isMitraOnline ? '● Online (Siap Kerja)' : '○ Offline',
                                style: TextStyle(color: _isMitraOnline ? Colors.green : Colors.grey, fontSize: 11),
                              ),
                              trailing: Switch(
                                value: _isMitraOnline,
                                activeColor: Colors.green,
                                onChanged: (val) {
                                  setState(() {
                                    _isMitraOnline = val;
                                  });
                                  _showSnackbar(_isMitraOnline ? 'Teknisi Budi Santoso diset ONLINE.' : 'Teknisi Budi Santoso diset OFFLINE.');
                                },
                              ),
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                )
              ],
            )
          ],
        ),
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
                Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                Icon(icon, color: color, size: 18),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                if (action != null)
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Colors.teal, size: 20),
                    onPressed: action,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
              ],
            )
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:projek_4/service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final service = SupabaseService(); // Instance dari service Supabase
  List<Map<String, dynamic>> siswaList = []; // List untuk menyimpan data siswa

  @override
  void initState() {
    super.initState();
    fetchData(); // Ambil data saat pertama kali halaman dibuka
  }

  // Fungsi mengambil data siswa dari Supabase
  Future<void> fetchData() async {
    final data = await service.fetchSiswa();
    setState(() {
      siswaList = data;
    });
  }

  // Fungsi edit data siswa (menampilkan dialog edit)
  Future<void> editSiswa(Map<String, dynamic> siswa) async {
    final namaController =
        TextEditingController(text: siswa['nama_lengkap'] ?? '');
    final hpController = TextEditingController(text: siswa['no_hp'] ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Data Siswa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Input untuk nama
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            // Input untuk no HP
            TextField(
              controller: hpController,
              decoration: const InputDecoration(labelText: 'No HP'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          // Tombol batal
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          // Tombol simpan perubahan
          ElevatedButton(
            onPressed: () async {
              await service.updateSiswa(
                siswa['id'], // Gunakan ID siswa
                {
                  'nama_lengkap': namaController.text,
                  'no_hp': hpController.text,
                },
              );
              Navigator.pop(context);
              fetchData(); // Refresh data setelah update
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // Fungsi hapus data siswa
  Future<void> deleteSiswa(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin menghapus data ini?'),
        actions: [
          // Tombol batal
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          // Tombol hapus
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await service.deleteSiswa(id); // Hapus dari database
      fetchData(); // Refresh data setelah delete
    }
  }

  // Fungsi menampilkan detail siswa
  void showDetail(Map<String, dynamic> siswa) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(siswa['nama_lengkap'] ?? '-'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('NISN: ${siswa['nisn'] ?? '-'}'),
            Text('Jenis Kelamin: ${siswa['jenis_kelamin'] ?? '-'}'),
            Text('Agama: ${siswa['agama'] ?? '-'}'),
            Text('No HP: ${siswa['no_hp'] ?? '-'}'),
            Text('Alamat: ${siswa['alamat'] ?? '-'}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Data Siswa'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: fetchData, // Tarik ke bawah untuk refresh data
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: siswaList.length,
          itemBuilder: (context, index) {
            final siswa = siswaList[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(siswa['nama_lengkap'] ?? '-'),
                subtitle: Text(
                  'NISN: ${siswa['nisn'] ?? '-'}\nHP: ${siswa['no_hp'] ?? '-'}',
                ),
                onTap: () => showDetail(siswa), // Klik untuk lihat detail
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tombol edit
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => editSiswa(siswa),
                    ),
                    // Tombol hapus
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteSiswa(siswa['id']),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

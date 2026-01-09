import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_page.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final List<Map<String, dynamic>> barang = [];

  final namaC = TextEditingController();
  final kategoriC = TextEditingController();
  final stokC = TextEditingController();
  final hargaC = TextEditingController();

  int editIndex = -1;

  @override
  void dispose() {
    namaC.dispose();
    kategoriC.dispose();
    stokC.dispose();
    hargaC.dispose();
    super.dispose();
  }

  void _clearForm() {
    namaC.clear();
    kategoriC.clear();
    stokC.clear();
    hargaC.clear();
  }

  void _simpanData() {
    if (namaC.text.isEmpty ||
        kategoriC.text.isEmpty ||
        stokC.text.isEmpty ||
        hargaC.text.isEmpty) {
      _snack("Semua field wajib diisi");
      return;
    }

    final stok = int.tryParse(stokC.text);
    final harga = int.tryParse(hargaC.text);

    if (stok == null || harga == null) {
      _snack("Stok & harga harus angka");
      return;
    }

    final data = {
      'nama': namaC.text,
      'kategori': kategoriC.text,
      'stok': stok,
      'harga': harga,
    };

    setState(() {
      editIndex == -1 ? barang.add(data) : barang[editIndex] = data;
      editIndex = -1;
    });

    _clearForm();
    Navigator.pop(context);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.deepPurple,
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void _showForm({int index = -1}) {
    if (index != -1) {
      editIndex = index;
      namaC.text = barang[index]['nama'];
      kategoriC.text = barang[index]['kategori'];
      stokC.text = barang[index]['stok'].toString();
      hargaC.text = barang[index]['harga'].toString();
    } else {
      editIndex = -1;
      _clearForm();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          editIndex == -1 ? "Tambah Barang" : "Edit Barang",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _input(namaC, "Nama Barang", Icons.inventory_2),
              _input(kategoriC, "Kategori", Icons.category),
              _input(stokC, "Stok", Icons.storage, number: true),
              _input(hargaC, "Harga", Icons.attach_money, number: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _simpanData,
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Inventori Barang",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        onPressed: () => _showForm(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Tambah", style: TextStyle(color: Colors.white)),
      ),

      body: barang.isEmpty
          ? const Center(
              child: Text(
                "Belum ada data barang",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: barang.length,
              itemBuilder: (context, i) {
                final b = barang[i];
                return Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        b['stok'].toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      b['nama'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Chip(
                        label: Text(b['kategori']),
                        backgroundColor: Colors.deepPurple.shade100,
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Rp ${b['harga']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.orange,
                                size: 20,
                              ),
                              onPressed: () => _showForm(index: i),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() => barang.removeAt(i));
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _input(
    TextEditingController c,
    String label,
    IconData icon, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : [],
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.deepPurple),
          labelText: label,
          filled: true,
          fillColor: Colors.deepPurple.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

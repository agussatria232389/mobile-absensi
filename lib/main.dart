import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/absensi.dart';
import 'services/absensi_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Absensi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AbsensiFormPage(),
    );
  }
}

class AbsensiFormPage extends StatefulWidget {
  const AbsensiFormPage({super.key});

  @override
  State<AbsensiFormPage> createState() => _AbsensiFormPageState();
}

class _AbsensiFormPageState extends State<AbsensiFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _kelasController = TextEditingController();
  final _deviceController = TextEditingController();
  String _jenisKelamin = 'Laki-Laki';
  bool _isLoading = false;

  final List<String> _jenisKelaminOptions = [
    'Laki-Laki',
    'Perempuan',
  ];

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final absensi = Absensi(
        nama: _namaController.text.trim(),
        nim: _nimController.text.trim(),
        kelas: _kelasController.text.trim(),
        jenisKelamin: _jenisKelamin,
        device: _deviceController.text.trim(),
      );

      try {
        final response = await AbsensiService.submitAbsensi(absensi);

        if (mounted) {
          if (response['status'] == 'success') {
            _showSuccessSnackBar(response['message']);
            _clearForm();
          } else {
            _showErrorSnackBar(response['message']);
          }
        }
      } catch (e) {
        if (mounted) {
          _showErrorSnackBar('Terjadi kesalahan: $e');
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(dynamic message) {
    String errorMessage = 'Terjadi kesalahan';

    if (message is String) {
      errorMessage = message;
    } else if (message is Map) {
      if (message['nim'] != null) {
        if (message['nim'] is List) {
          errorMessage = message['nim'][0];
        } else {
          errorMessage = message['nim'].toString();
        }
      } else if (message['nama'] != null) {
        if (message['nama'] is List) {
          errorMessage = message['nama'][0];
        } else {
          errorMessage = message['nama'].toString();
        }
      } else if (message['kelas'] != null) {
        if (message['kelas'] is List) {
          errorMessage = message['kelas'][0];
        } else {
          errorMessage = message['kelas'].toString();
        }
      } else if (message['device'] != null) {
        if (message['device'] is List) {
          errorMessage = message['device'][0];
        } else {
          errorMessage = message['device'].toString();
        }
      } else if (message['message'] != null) {
        errorMessage = message['message'].toString();
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                errorMessage,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Tutup',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _showDebugInfo() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Informasi Debug'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('URL: https://absensi-mobile.primakarauniversity.ac.id/api/absensi'),
              const SizedBox(height: 8),
              Text('Nama: ${_namaController.text}'),
              const SizedBox(height: 8),
              Text('NIM: ${_nimController.text}'),
              const SizedBox(height: 8),
              Text('Kelas: ${_kelasController.text}'),
              const SizedBox(height: 8),
              Text('Jenis Kelamin: $_jenisKelamin'),
              const SizedBox(height: 8),
              Text('Device: ${_deviceController.text}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _clearForm() {
    _namaController.clear();
    _nimController.clear();
    _kelasController.clear();
    _deviceController.clear();
    setState(() {
      _jenisKelamin = 'Laki-Laki';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Form Absensi'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: _showDebugInfo,
            tooltip: 'Debug Info',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Mahasiswa',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          hintText: 'Masukkan nama lengkap',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _nimController,
                        decoration: const InputDecoration(
                          labelText: 'NIM',
                          hintText: 'Masukkan NIM',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.badge),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'NIM tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _kelasController,
                        decoration: const InputDecoration(
                          labelText: 'Kelas',
                          hintText: 'Masukkan kelas',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.class_),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kelas tidak boleh kosong';
                          }
                          return null;
                        },
                        textCapitalization: TextCapitalization.characters,
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Jenis Kelamin',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final gender in _jenisKelaminOptions)
                        RadioListTile<String>(
                          title: Text(gender),
                          value: gender,
                          groupValue: _jenisKelamin,
                          onChanged: (value) {
                            setState(() {
                              _jenisKelamin = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Device',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _deviceController,
                        decoration: const InputDecoration(
                          labelText: 'Device',
                          hintText: 'Masukkan device yang digunakan',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.smartphone),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Device tidak boleh kosong';
                          }
                          return null;
                        },
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text('Mengirim...'),
                          ],
                        )
                      : const Text(
                          'Kirim Absensi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kelasController.dispose();
    _deviceController.dispose();
    super.dispose();
  }
}
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String _extractErrorMessage(Map<String, dynamic> data, String fallbackMessage) {
    if (data['errors'] != null && data['errors'] is Map<String, dynamic>) {
      final errors = data['errors'] as Map<String, dynamic>;

      if (errors.isNotEmpty) {
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }

        return firstError.toString();
      }
    }

    return data['message']?.toString() ?? fallbackMessage;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('LOGIN URL: $url');
      print('STATUS CODE: ${response.statusCode}');
      print('RESPONSE BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        final token = data['data']['authorization']['token'];

        await _storage.write(key: 'token', value: token);

        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil.',
          'data': data['data'],
        };
      }

      return {
        'success': false,
        'message': _extractErrorMessage(data, 'Login gagal.'),
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Koneksi timeout. Server terlalu lama merespons.',
      };
    } on SocketException {
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
      };
    } on FormatException {
      return {
        'success': false,
        'message':
            'Response server tidak valid. Pastikan URL API benar dan Laravel mengembalikan JSON.',
      };
    } catch (e) {
      print('LOGIN ERROR: $e');

      return {
        'success': false,
        'message': 'Terjadi kesalahan saat login.',
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String namaLengkap,
    required String email,
    required String password,
    required String nim,
    required String jurusan,
    required int semester,
    required String kampus,
    required String noHp,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/auth/register');

      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'nama_lengkap': namaLengkap,
              'email': email,
              'password': password,
              'nim': nim,
              'jurusan': jurusan,
              'semester': semester,
              'kampus': kampus,
              'no_hp': noHp,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('REGISTER URL: $url');
      print('STATUS CODE: ${response.statusCode}');
      print('RESPONSE BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
    data['status'] == true) {
  return {
    'success': true,
    'message': data['message'] ?? 'Register berhasil.',
    'data': data['data'],
  };
}

      return {
        'success': false,
        'message': _extractErrorMessage(data, 'Register gagal.'),
        'errors': data['errors'],
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Koneksi timeout. Server terlalu lama merespons.',
      };
    } on SocketException {
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
      };
    } on FormatException {
      return {
        'success': false,
        'message':
            'Response server tidak valid. Pastikan URL API benar dan Laravel mengembalikan JSON.',
      };
    } catch (e) {
      print('REGISTER ERROR: $e');

      return {
        'success': false,
        'message': 'Terjadi kesalahan saat register.',
      };
    }
  }

  Future<Map<String, dynamic>> getDashboard() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/dashboard');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('DASHBOARD URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Dashboard berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat dashboard.',
    };
  } catch (e) {
    print('DASHBOARD ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat dashboard.',
    };
  }
}

  Future<Map<String, dynamic>> getMataKuliah() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/mata-kuliah');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET MATA KULIAH URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Data mata kuliah berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat data mata kuliah.',
    };
  } catch (e) {
    print('GET MATA KULIAH ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat mata kuliah.',
    };
  }
}

Future<Map<String, dynamic>> deleteMataKuliah(int idMataKuliah) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/mata-kuliah/$idMataKuliah');

    final response = await http
        .delete(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('DELETE MATA KULIAH URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 204) &&
        (data['status'] == true || response.statusCode == 204)) {
      return {
        'success': true,
        'message': data['message'] ?? 'Mata kuliah berhasil dihapus.',
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal menghapus mata kuliah.',
    };
  } catch (e) {
    print('DELETE MATA KULIAH ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menghapus mata kuliah.',
    };
  }
}

  Future<Map<String, dynamic>> createMataKuliah({
  required String namaMataKuliah,
  required String namaDosen,
  required String hari,
  required String jamMulai,
  required String jamSelesai,
  required String ruangan,
  required String warnaLabel,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/mata-kuliah');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'nama_mata_kuliah': namaMataKuliah,
            'nama_dosen': namaDosen,
            'hari': hari,
            'jam_mulai': jamMulai,
            'jam_selesai': jamSelesai,
            'ruangan': ruangan,
            'warna_label': warnaLabel,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE MATA KULIAH URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Mata kuliah berhasil ditambahkan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(
        data,
        'Gagal menambahkan mata kuliah.',
      ),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('CREATE MATA KULIAH ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menambahkan mata kuliah.',
    };
  }
}

Future<Map<String, dynamic>> updateMataKuliah({
  required int idMataKuliah,
  required String namaMataKuliah,
  required String namaDosen,
  required String hari,
  required String jamMulai,
  required String jamSelesai,
  required String ruangan,
  required String warnaLabel,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/mata-kuliah/$idMataKuliah');

    final response = await http
        .put(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'nama_mata_kuliah': namaMataKuliah,
            'nama_dosen': namaDosen,
            'hari': hari,
            'jam_mulai': jamMulai,
            'jam_selesai': jamSelesai,
            'ruangan': ruangan,
            'warna_label': warnaLabel,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('UPDATE MATA KULIAH URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Mata kuliah berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(
        data,
        'Gagal memperbarui mata kuliah.',
      ),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('UPDATE MATA KULIAH ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui mata kuliah.',
    };
  }
}


  Future<Map<String, dynamic>> getTugas() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/tugas');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET TUGAS URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Data tugas berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat data tugas.',
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('GET TUGAS ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat tugas.',
    };
  }
}

Future<Map<String, dynamic>> createTugas({
  required int idMataKuliah,
  required String judulTugas,
  required String deskripsi,
  required String deadline,
  required String prioritas,
  required String status,
  String? reminderAt,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/tugas');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'id_mata_kuliah': idMataKuliah,
            'judul_tugas': judulTugas,
            'deskripsi': deskripsi,
            'deadline': deadline,
            'prioritas': prioritas,
            'status': status,
            'reminder_at': reminderAt,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE TUGAS URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Tugas berhasil ditambahkan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal menambahkan tugas.'),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server.',
    };
  } on FormatException {
    return {
      'success': false,
      'message': 'Response server tidak valid.',
    };
  } catch (e) {
    print('CREATE TUGAS ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menambahkan tugas.',
    };
  }
}

Future<Map<String, dynamic>> updateTugas({
  required int idTugas,
  required int idMataKuliah,
  required String judulTugas,
  required String deskripsi,
  required String deadline,
  required String prioritas,
  required String status,
  String? reminderAt,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/tugas/$idTugas');

    final response = await http
        .put(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'id_mata_kuliah': idMataKuliah,
            'judul_tugas': judulTugas,
            'deskripsi': deskripsi,
            'deadline': deadline,
            'prioritas': prioritas,
            'status': status,
            'reminder_at': reminderAt,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('UPDATE TUGAS URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Tugas berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal memperbarui tugas.'),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server.',
    };
  } on FormatException {
    return {
      'success': false,
      'message': 'Response server tidak valid.',
    };
  } catch (e) {
    print('UPDATE TUGAS ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui tugas.',
    };
  }
}

Future<Map<String, dynamic>> deleteTugas(int idTugas) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/tugas/$idTugas');

    final response = await http
        .delete(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('DELETE TUGAS URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (response.statusCode == 200 || response.statusCode == 204) {
      return {
        'success': true,
        'message': data['message'] ?? 'Tugas berhasil dihapus.',
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal menghapus tugas.',
    };
  } catch (e) {
    print('DELETE TUGAS ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menghapus tugas.',
    };
  }
}

Future<Map<String, dynamic>> getChecklistTugas(int idTugas) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/tugas/$idTugas/checklist');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET CHECKLIST URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Checklist berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat checklist.',
    };
  } catch (e) {
    print('GET CHECKLIST ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat checklist.',
    };
  }
}

Future<Map<String, dynamic>> createChecklist({
  required int idTugas,
  required String isiChecklist,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/tugas/$idTugas/checklist');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'isi_checklist': isiChecklist,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE CHECKLIST URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Checklist berhasil ditambahkan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal menambahkan checklist.'),
    };
  } catch (e) {
    print('CREATE CHECKLIST ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menambahkan checklist.',
    };
  }
}

Future<Map<String, dynamic>> updateStatusChecklist({
  required int idChecklist,
  required bool statusSelesai,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/checklist/$idChecklist/status');

    final response = await http
        .patch(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'status_selesai': statusSelesai,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('UPDATE STATUS CHECKLIST URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Status checklist berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(
        data,
        'Gagal memperbarui status checklist.',
      ),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('UPDATE STATUS CHECKLIST ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui checklist.',
    };
  }
}

Future<Map<String, dynamic>> deleteChecklist(int idChecklist) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/checklist/$idChecklist');

    final response = await http
        .delete(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('DELETE CHECKLIST URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (response.statusCode == 200 || response.statusCode == 204) {
      return {
        'success': true,
        'message': data['message'] ?? 'Checklist berhasil dihapus.',
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal menghapus checklist.',
    };
  } catch (e) {
    print('DELETE CHECKLIST ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menghapus checklist.',
    };
  }
}

Future<Map<String, dynamic>> getCatatan() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/catatan');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET CATATAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Data catatan berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat catatan.',
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('GET CATATAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat catatan.',
    };
  }
}

Future<Map<String, dynamic>> toggleFavoriteCatatan(int idCatatan) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/catatan/$idCatatan/favorite');

    final response = await http
        .patch(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('TOGGLE FAVORITE CATATAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Favorite berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memperbarui favorite.',
    };
  } catch (e) {
    print('TOGGLE FAVORITE CATATAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui favorite.',
    };
  }
}

Future<Map<String, dynamic>> deleteCatatan(int idCatatan) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/catatan/$idCatatan');

    final response = await http
        .delete(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('DELETE CATATAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (response.statusCode == 200 || response.statusCode == 204) {
      return {
        'success': true,
        'message': data['message'] ?? 'Catatan berhasil dihapus.',
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal menghapus catatan.',
    };
  } catch (e) {
    print('DELETE CATATAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menghapus catatan.',
    };
  }
}

Future<Map<String, dynamic>> createCatatan({
  required int idMataKuliah,
  required String judulCatatan,
  required String isiCatatan,
  required bool isFavorite,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/catatan');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'id_mata_kuliah': idMataKuliah,
            'judul_catatan': judulCatatan,
            'isi_catatan': isiCatatan,
            'is_favorite': isFavorite,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE CATATAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Catatan berhasil ditambahkan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal menambahkan catatan.'),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('CREATE CATATAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menambahkan catatan.',
    };
  }
}

Future<Map<String, dynamic>> updateCatatan({
  required int idCatatan,
  required int idMataKuliah,
  required String judulCatatan,
  required String isiCatatan,
  required bool isFavorite,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/catatan/$idCatatan');

    final response = await http
        .put(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'id_mata_kuliah': idMataKuliah,
            'judul_catatan': judulCatatan,
            'isi_catatan': isiCatatan,
            'is_favorite': isFavorite,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('UPDATE CATATAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Catatan berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal memperbarui catatan.'),
    };
  } on TimeoutException {
    return {
      'success': false,
      'message': 'Koneksi timeout. Server terlalu lama merespons.',
    };
  } on SocketException {
    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server. Pastikan Laravel sedang berjalan.',
    };
  } on FormatException {
    return {
      'success': false,
      'message':
          'Response server tidak valid. Pastikan Laravel mengembalikan JSON.',
    };
  } catch (e) {
    print('UPDATE CATATAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui catatan.',
    };
  }
}

Future<Map<String, dynamic>> getTransaksiSummary() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/transaksi-keuangan/summary');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET TRANSAKSI SUMMARY URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Summary transaksi berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat summary transaksi.',
    };
  } catch (e) {
    print('GET TRANSAKSI SUMMARY ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat summary transaksi.',
    };
  }
}

Future<Map<String, dynamic>> getAnggaranSummary() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/anggaran-bulanan/summary');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET ANGGARAN SUMMARY URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Summary anggaran berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat summary anggaran.',
    };
  } catch (e) {
    print('GET ANGGARAN SUMMARY ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat summary anggaran.',
    };
  }
}

Future<Map<String, dynamic>> getTransaksiKeuangan() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/transaksi-keuangan');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET TRANSAKSI KEUANGAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Data transaksi berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat data transaksi.',
    };
  } catch (e) {
    print('GET TRANSAKSI KEUANGAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat transaksi.',
    };
  }
}

Future<Map<String, dynamic>> getKategoriKeuangan() async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/kategori-keuangan');

    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('GET KATEGORI KEUANGAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Kategori berhasil dimuat.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal memuat kategori.',
    };
  } catch (e) {
    print('GET KATEGORI KEUANGAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memuat kategori.',
    };
  }
}

Future<Map<String, dynamic>> createTransaksiKeuangan({
  required int idKategori,
  required String tipe,
  required double nominal,
  required String tanggal,
  required String catatan,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/transaksi-keuangan');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'id_kategori': idKategori,
            'tipe': tipe,
            'nominal': nominal,
            'tanggal': tanggal,
            'catatan': catatan,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE TRANSAKSI URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Transaksi berhasil ditambahkan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal menambahkan transaksi.'),
    };
  } catch (e) {
    print('CREATE TRANSAKSI ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menambahkan transaksi.',
    };
  }
}

Future<Map<String, dynamic>> updateTransaksiKeuangan({
  required int idTransaksi,
  required int idKategori,
  required String tipe,
  required double nominal,
  required String tanggal,
  required String catatan,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/transaksi-keuangan/$idTransaksi');

    final response = await http
        .put(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'id_kategori': idKategori,
            'tipe': tipe,
            'nominal': nominal,
            'tanggal': tanggal,
            'catatan': catatan,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('UPDATE TRANSAKSI URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Transaksi berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal memperbarui transaksi.'),
    };
  } catch (e) {
    print('UPDATE TRANSAKSI ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui transaksi.',
    };
  }
}

Future<Map<String, dynamic>> deleteTransaksiKeuangan(int idTransaksi) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/transaksi-keuangan/$idTransaksi');

    final response = await http
        .delete(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    print('DELETE TRANSAKSI URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (response.statusCode == 200 || response.statusCode == 204) {
      return {
        'success': true,
        'message': data['message'] ?? 'Transaksi berhasil dihapus.',
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Gagal menghapus transaksi.',
    };
  } catch (e) {
    print('DELETE TRANSAKSI ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menghapus transaksi.',
    };
  }
}

Future<Map<String, dynamic>> createKategoriKeuangan({
  required String namaKategori,
  required String tipe,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/kategori-keuangan');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'nama_kategori': namaKategori,
            'tipe': tipe,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE KATEGORI URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Kategori berhasil ditambahkan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal menambahkan kategori.'),
    };
  } catch (e) {
    print('CREATE KATEGORI ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menambahkan kategori.',
    };
  }
}

Future<Map<String, dynamic>> createAnggaranBulanan({
  required int bulan,
  required int tahun,
  required double nominalAnggaran,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/anggaran-bulanan');

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'bulan': bulan,
            'tahun': tahun,
            'nominal_anggaran': nominalAnggaran,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('CREATE ANGGARAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Anggaran berhasil disimpan.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal menyimpan anggaran.'),
    };
  } catch (e) {
    print('CREATE ANGGARAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat menyimpan anggaran.',
    };
  }
}

Future<Map<String, dynamic>> updateAnggaranBulanan({
  required int idAnggaran,
  required int bulan,
  required int tahun,
  required double nominalAnggaran,
}) async {
  try {
    final token = await getToken();

    final url = Uri.parse('${ApiConfig.baseUrl}/anggaran-bulanan/$idAnggaran');

    final response = await http
        .put(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'bulan': bulan,
            'tahun': tahun,
            'nominal_anggaran': nominalAnggaran,
          }),
        )
        .timeout(const Duration(seconds: 10));

    print('UPDATE ANGGARAN URL: $url');
    print('STATUS CODE: ${response.statusCode}');
    print('RESPONSE BODY: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['status'] == true) {
      return {
        'success': true,
        'message': data['message'] ?? 'Anggaran berhasil diperbarui.',
        'data': data['data'],
      };
    }

    return {
      'success': false,
      'message': _extractErrorMessage(data, 'Gagal memperbarui anggaran.'),
    };
  } catch (e) {
    print('UPDATE ANGGARAN ERROR: $e');

    return {
      'success': false,
      'message': 'Terjadi kesalahan saat memperbarui anggaran.',
    };
  }
}

  Future<void> logout() async {
    await _storage.delete(key: 'token');
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }
}
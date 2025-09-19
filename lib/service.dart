import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service untuk mengelola CRUD dan query tambahan pada tabel Supabase
class SupabaseService {
  final supabase = Supabase.instance.client;

  /// Mengecek apakah ada koneksi internet
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // ==================== CREATE ====================
  /// Menambahkan data siswa baru ke tabel `data_siswa`
  /// [data] berisi map kolom sesuai dengan struktur tabel di Supabase
  Future<void> insertSiswa(Map<String, dynamic> data) async {
    if (!(await hasInternetConnection())) {
      throw Exception('Tidak ada koneksi internet. Silakan cek koneksi Anda.');
    }
    try {
      await supabase.from('data_siswa').insert(data);
    } catch (e) {
      if (e is PostgrestException) {
        throw _handlePostgrestException(e);
      }
      throw Exception('Gagal menyimpan data: ${e.toString()}');
    }
  }

  // ==================== READ ====================
  /// Mengambil semua data siswa dari tabel `data_siswa`
  /// Data diurutkan berdasarkan kolom `id`
  Future<List<Map<String, dynamic>>> fetchSiswa() async {
    if (!(await hasInternetConnection())) {
      throw Exception('Tidak ada koneksi internet.');
    }
    try {
      final response = await supabase.from('data_siswa').select().order('id');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      if (e is PostgrestException) {
        throw _handlePostgrestException(e);
      }
      throw Exception('Gagal mengambil data: ${e.toString()}');
    }
  }

  // ==================== UPDATE ====================
  /// Mengupdate data siswa berdasarkan [id]
  /// [data] berisi kolom yang ingin diupdate
  Future<void> updateSiswa(int id, Map<String, dynamic> data) async {
    if (!(await hasInternetConnection())) {
      throw Exception('Tidak ada koneksi internet.');
    }
    try {
      await supabase.from('data_siswa').update(data).eq('id', id);
    } catch (e) {
      if (e is PostgrestException) {
        throw _handlePostgrestException(e);
      }
      throw Exception('Gagal mengupdate data: ${e.toString()}');
    }
  }

  // ==================== DELETE ====================
  /// Menghapus data siswa berdasarkan [id]
  Future<void> deleteSiswa(int id) async {
    if (!(await hasInternetConnection())) {
      throw Exception('Tidak ada koneksi internet.');
    }
    try {
      await supabase.from('data_siswa').delete().eq('id', id);
    } catch (e) {
      if (e is PostgrestException) {
        throw _handlePostgrestException(e);
      }
      throw Exception('Gagal menghapus data: ${e.toString()}');
    }
  }

  // ==================== FETCH LOCATIONS ====================
  /// Contoh tambahan: mengambil data dari tabel `locations`
  Future<List<Map<String, dynamic>>> fetchLocations() async {
    if (!(await hasInternetConnection())) {
      throw Exception('Tidak ada koneksi internet.');
    }
    try {
      final response = await supabase.from('locations').select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      if (e is PostgrestException) {
        throw _handlePostgrestException(e);
      }
      throw Exception('Gagal mengambil data locations: ${e.toString()}');
    }
  }

  // ==================== ERROR HANDLING ====================
  /// Fungsi untuk menangani error dari Supabase/PostgreSQL
  Exception _handlePostgrestException(PostgrestException e) {
    switch (e.code) {
      case '23505':
        return Exception('Data sudah ada (duplikat). Periksa NISN/NIK.');
      case '23502':
        final field = _extractFieldFromError(e.message ?? '');
        return Exception('Field $field wajib diisi.');
      case '23503':
        return Exception('Data referensi tidak valid.');
      case '42703':
        return Exception('Kolom tidak ditemukan di database.');
      case '42P01':
        return Exception('Tabel tidak ditemukan.');
      default:
        return Exception('Error database: ${e.message}');
    }
  }

  /// Ekstrak nama field dari pesan error Supabase
  String _extractFieldFromError(String message) {
    final regex = RegExp(r'column "([^"]+)"');
    final match = regex.firstMatch(message);
    return match?.group(1) ?? 'tidak diketahui';
  }
}

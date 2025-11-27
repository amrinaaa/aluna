class AddJournalValidator {
  static String? validateKategori(String? value) {
    if (value == null || value.isEmpty) {
      return "Kategori tidak boleh kosong";
    }
    return null;
  }

  static String? validateJudul(String? value) {
    if (value == null || value.isEmpty) {
      return "Judul tidak boleh kosong";
    } else if (value.length < 3) {
      return "Judul minimal 3 karakter";
    }
    return null;
  }

  static String? validateIsi(String? value) {
    if (value == null || value.isEmpty) {
      return "Isi jurnal tidak boleh kosong";
    } else if (value.length < 10) {
      return "Isi jurnal minimal 10 karakter";
    }
    return null;
  }
}

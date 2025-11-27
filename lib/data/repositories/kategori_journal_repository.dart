import 'package:drift/drift.dart';
import '../local/journal_dao.dart';
import 'package:papb_project/data/remote/kategori_journal_remote.dart';
import 'package:papb_project/domain/models/kategori_journal_models.dart' as category_domain;
import 'package:papb_project/data/local/app_database.dart';

class CategoryRepository {
  final CategoryApi categoryApi;
  final JournalDao journalDao;

  CategoryRepository(this.categoryApi, this.journalDao);

  Future<void> createCategory({
    required String name,
    String? coverImagePath,
  }) async {
    String? coverUrl;
    if (coverImagePath != null) {
      coverUrl = await categoryApi.uploadCoverImage(coverImagePath);
    }
    final category_domain.JournalCategory newCategoryData =
    await categoryApi.addCategory(
      name: name,
      coverUrl: coverUrl,
    );
    await journalDao.insertCategory(
      CatJournalCompanion.insert(
        id: newCategoryData.id,
        userId: newCategoryData.userId,
        name: newCategoryData.name,
        coverUrl: Value(newCategoryData.coverUrl),
      ),
    );
  }

  Stream<List<JournalCategory>> watchCategoriesByUserId(String userId) {
    return journalDao.watchCategoriesByUserId(userId);
  }

  Future<void> deleteCategory(String categoryId) async {
    await categoryApi.deleteCategory(categoryId);
    await journalDao.deleteCategory(categoryId);
  }

  Future<JournalCategory?> getCategoryById(String categoryId) {
    return journalDao.getCategoryById(categoryId);
  }
}
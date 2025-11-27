import 'package:drift/drift.dart';
import '../local/journal_dao.dart';
import '../remote/journal_remote.dart';
import '../local/app_database.dart';
import 'package:papb_project/domain/models/journal_models.dart' as domain;

class JournalRepository {
  final JournalApi journalApi;
  final JournalDao journalDao;

  JournalRepository(this.journalApi, this.journalDao);

  Future<void> createJournal({
    required String title,
    required String content,
    String? categoryId,
  }) async {
    final domain.Journal newJournalData = await journalApi.addJournal(
      title: title,
      content: content,
      categoryId: categoryId,
    );
    await journalDao.insertJournal(
      JournalsCompanion.insert(
        id: newJournalData.id,
        userId: newJournalData.userId,
        title: newJournalData.title,
        content: newJournalData.content,
        createdAt: newJournalData.createdAt,
        updatedAt: newJournalData.updatedAt,
        categoryId: Value(newJournalData.categoryId),
      ),
    );
  }

  // Method ini sudah benar
  Stream<List<Journal>> watchJournalsByUserId(String userId) {
    return journalDao.watchJournalsByUserId(userId);
  }

  Stream<List<Journal>> watchJournalsByCategoryId(String categoryId) {
    return journalDao.watchJournalsByCategoryId(categoryId);
  }

  Future<void> deleteJournal(String journalId) async {
    await journalApi.deleteJournal(journalId);
    await journalDao.deleteJournal(journalId);
  }

  Future<Journal?> getJournalById(String journalId) {
    return journalDao.getJournalById(journalId);
  }

  Stream<Journal?> watchJournalById(String journalId) {
    return journalDao.watchJournalById(journalId);
  }

  Future<void> updateJournal({
    required String journalId,
    required String title,
    required String content,
    String? categoryId,
  }) async {
    final updatedJournalData = await journalApi.updateJournal(
      journalId: journalId,
      title: title,
      content: content,
      categoryId: categoryId,
    );

    await journalDao.updateJournal(
      JournalsCompanion(
        id: Value(updatedJournalData.id),
        userId: Value(updatedJournalData.userId),
        title: Value(updatedJournalData.title),
        content: Value(updatedJournalData.content),
        createdAt: Value(updatedJournalData.createdAt),
        updatedAt: Value(updatedJournalData.updatedAt),
        categoryId: Value(updatedJournalData.categoryId),
      ),
    );
  }
}
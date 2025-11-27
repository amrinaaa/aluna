import 'package:drift/drift.dart';
import 'package:papb_project/data/local/app_database.dart';

part 'journal_dao.g.dart';

@DriftAccessor(tables: [Journals, CatJournal])
class JournalDao extends DatabaseAccessor<AppDatabase> with _$JournalDaoMixin {
  JournalDao(AppDatabase db) : super(db);

  Future<void> insertJournal(JournalsCompanion journal) {
    return into(journals).insert(journal);
  }

  Stream<List<Journal>> watchJournalsByUserId(String userId) {
    return (select(journals)..where((j) => j.userId.equals(userId))).watch();
  }

  Future<int> deleteJournal(String id) {
    return (delete(journals)..where((j) => j.id.equals(id))).go();
  }

  Future<void> insertCategory(CatJournalCompanion category) {
    return into(catJournal).insert(category);
  }

  Stream<List<JournalCategory>> watchCategoriesByUserId(String userId) {
    return (select(catJournal)..where((c) => c.userId.equals(userId))).watch();
  }

  Stream<List<Journal>> watchJournalsByCategoryId(String categoryId) {
    return (select(journals)..where((j) => j.categoryId.equals(categoryId))).watch();
  }

  Future<int> deleteCategory(String id) {
    return (delete(catJournal)..where((c) => c.id.equals(id))).go();
  }

  Future<Journal?> getJournalById(String id) {
    return (select(journals)..where((j) => j.id.equals(id))).getSingleOrNull();
  }

  Future<JournalCategory?> getCategoryById(String id) {
    return (select(catJournal)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateJournal(JournalsCompanion journal) {
    return (update(journals)..where((j) => j.id.equals(journal.id.value))).write(journal);
  }

  Stream<Journal?> watchJournalById(String id) {
    return (select(journals)..where((j) => j.id.equals(id))).watchSingleOrNull();
  }
}
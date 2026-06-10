import '../database/database_helper.dart';
import '../models/feedback_model.dart';

abstract class FeedbackRepository {
  Future<int> insertFeedback(FeedbackModel feedback);
  Future<List<FeedbackModel>> getAllFeedback();
}

class FeedbackRepositoryImpl implements FeedbackRepository {
  final DatabaseHelper _dbHelper;

  FeedbackRepositoryImpl(this._dbHelper);

  @override
  Future<int> insertFeedback(FeedbackModel feedback) async {
    final db = await _dbHelper.database;
    return await db.insert('feedback', feedback.toMap());
  }

  @override
  Future<List<FeedbackModel>> getAllFeedback() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('feedback', orderBy: 'id DESC');

    return List.generate(maps.length, (i) {
      return FeedbackModel.fromMap(maps[i]);
    });
  }
}

import 'package:flutter/foundation.dart';
import 'package:offline_posts_manager/data/database/database_helper.dart';
import '../data/models/post.dart';

enum PostStatus { initial, loading, success, error }

class PostProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  
  List<Post> _posts = [];
  Post? _selectedPost;
  PostStatus _status = PostStatus.initial;
  String? _error;

  List<Post> get posts => [..._posts];
  Post? get selectedPost => _selectedPost;
  PostStatus get status => _status;
  String? get error => _error;
  bool get isLoading => _status == PostStatus.loading;
  bool get hasError => _status == PostStatus.error;

  Future<void> loadPosts() async {
    _setStatus(PostStatus.loading);
    try {
      _posts = await _db.getAllPosts();
      _setStatus(PostStatus.success);
    } catch (e) {
      _setError('Failed to load posts: ${e.toString()}');
    }
  }

  Future<void> loadPost(int id) async {
    _setStatus(PostStatus.loading);
    try {
      _selectedPost = await _db.getPost(id);
      if (_selectedPost == null) {
        _setError('Post not found');
      } else {
        _setStatus(PostStatus.success);
      }
    } catch (e) {
      _setError('Failed to load post: ${e.toString()}');
    }
  }

  Future<bool> createPost(Post post) async {
    _setStatus(PostStatus.loading);
    try {
      final id = await _db.insertPost(post);
      if (id > 0) {
        await loadPosts(); 
        _setStatus(PostStatus.success);
        return true;
      }
      throw Exception('Insert returned invalid ID');
    } catch (e) {
      _setError('Failed to create post: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updatePost(Post post) async {
    if (post.id == null) return false;
    
    _setStatus(PostStatus.loading);
    try {
      final rows = await _db.updatePost(post);
      if (rows > 0) {
        await loadPosts();
        if (_selectedPost?.id == post.id) {
          _selectedPost = post.copyWith(updatedAt: DateTime.now());
        }
        _setStatus(PostStatus.success);
        return true;
      }
      throw Exception('Update affected 0 rows');
    } catch (e) {
      _setError('Failed to update post: ${e.toString()}');
      return false;
    }
  }

  Future<bool> deletePost(int id) async {
    _setStatus(PostStatus.loading);
    try {
      final rows = await _db.deletePost(id);
      if (rows > 0) {
        await loadPosts();
        if (_selectedPost?.id == id) {
          _selectedPost = null;
        }
        _setStatus(PostStatus.success);
        return true;
      }
      throw Exception('Delete affected 0 rows');
    } catch (e) {
      _setError('Failed to delete post: ${e.toString()}');
      return false;
    }
  }

  List<Post> searchPosts(String query) {
    if (query.trim().isEmpty) return _posts;
    final lowerQuery = query.toLowerCase();
    return _posts.where((post) {
      return post.title.toLowerCase().contains(lowerQuery) ||
             post.content.toLowerCase().contains(lowerQuery) ||
             post.author.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  void clearSelection() {
    _selectedPost = null;
    notifyListeners();
  }

  void _setStatus(PostStatus status) {
    _status = status;
    if (status == PostStatus.error) _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    _status = PostStatus.error;
    debugPrint(' PostProvider Error: $message');
    notifyListeners();
  }

  void clearError() {
    _error = null;
    if (_status == PostStatus.error) {
      _status = PostStatus.initial;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadPosts();
  }
}
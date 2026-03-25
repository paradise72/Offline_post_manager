import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';  

import '../providers/post_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/empty_state.dart';
import 'post_form_screen.dart';
import 'post_detail_screen.dart';
import '../data/models/post.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  List<Post> _filteredPosts = [];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PostProvider>().loadPosts();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!mounted) return;
    final provider = context.read<PostProvider>();
    setState(() {
      _filteredPosts = provider.searchPosts(_searchCtrl.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Posts'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search posts...',
                prefixIcon: const Icon(LucideIcons.search, color: Colors.grey),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, color: Colors.grey),
                        onPressed: () {
                          _searchCtrl.clear();
                          _onSearchChanged();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Consumer<PostProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.posts.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  SizedBox(height: 16),
                  Text('Loading posts...', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          if (provider.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.circleAlert,  
                    size: 48, 
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.error ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.loadPosts(),
                    icon: const Icon(LucideIcons.refreshCw),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final posts = _searchCtrl.text.isEmpty 
              ? provider.posts 
              : _filteredPosts;

          if (posts.isEmpty) {
            return EmptyStateWidget(
              onRefresh: provider.refresh,
              message: _searchCtrl.text.isNotEmpty 
                  ? 'No posts match "${_searchCtrl.text}"'
                  : 'No posts yet',
              subtitle: _searchCtrl.text.isNotEmpty
                  ? 'Try a different search term'
                  : 'Tap + to create your first post',
            );
          }

          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: posts.length,
              itemBuilder: (ctx, i) => PostCard(
                post: posts[i],
                onView: () => _navigateToDetail(ctx, posts[i]),
                onEdit: () => _navigateToForm(ctx, posts[i]),
                onDelete: () => _confirmDelete(ctx, posts[i].id),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context),
        icon: const Icon(LucideIcons.plus),
        label: const Text('New Post'),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, Post post) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => PostDetailScreen(post: post),
        transitionsBuilder: (_, a, __, c) => 
            FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  // 🔹 FIX: _navigateToForm - properly closed, no nested methods
  Future<void> _navigateToForm(BuildContext context, [Post? post]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostFormScreen(post: post),
      ),
    );
    
    if (!context.mounted) return;  
    if (result == true) {
      context.read<PostProvider>().refresh();
    }
  }  


  Future<void> _confirmDelete(BuildContext context, int? id) async {
    if (id == null) return;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(LucideIcons.trash2, color: Colors.red),
            SizedBox(width: 10),
            Text('Delete Post'),
          ],
        ),
        content: const Text('This action cannot be undone. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    
    final provider = context.read<PostProvider>();
    final success = await provider.deletePost(id);  
    
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Post deleted' : 'Delete failed'),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';  // ✅ Use Provider pattern

// ✅ FIX #1: Correct relative import paths
import '../data/models/post.dart';              // ✅ Post model
import '../providers/post_provider.dart';       // ✅ Use PostProvider (not direct DB)
import '../core/utils/helpers.dart';            // ✅ For UIHelper, ValidationHelper

class PostFormScreen extends StatefulWidget {
  final Post? post;
  const PostFormScreen({super.key, this.post});

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  late final TextEditingController _authorCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // ✅ Initialize controllers with existing post data (if editing)
    _titleCtrl = TextEditingController(text: widget.post?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.post?.content ?? '');
    _authorCtrl = TextEditingController(text: widget.post?.author ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _authorCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePost() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      // ✅ Create Post object
      final post = Post(
        id: widget.post?.id,
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        author: _authorCtrl.text.trim(),
        createdAt: widget.post?.createdAt ?? DateTime.now(),
        updatedAt: widget.post != null ? DateTime.now() : null,
      );

      // ✅ Use PostProvider (not direct DatabaseHelper)
      final provider = context.read<PostProvider>();
      final success = widget.post == null
          ? await provider.createPost(post)
          : await provider.updatePost(post);

      if (mounted) {
        if (success) {
          UIHelper.showSnackBar(context, widget.post == null ? 'Post created!' : 'Post updated!');
          if (mounted) Navigator.pop(context, true); // Return success to caller
        } else {
          UIHelper.showSnackBar(context, provider.error ?? 'Save failed', isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        UIHelper.showSnackBar(context, 'Error: ${e.toString()}', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.post != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? '✏️ Edit Post' : '➕ New Post'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(LucideIcons.check),
              onPressed: _savePost,
              tooltip: 'Save',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ✅ Title Field
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: 'Title *',
                prefixIcon: const Icon(LucideIcons.heading),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => ValidationHelper.validateRequired(v, 'Title'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            
            // ✅ Content Field - FIX #2: LucideIcons.alignLeft → LucideIcons.alignLeft or fallback
            TextFormField(
              controller: _contentCtrl,
              decoration: InputDecoration(
                labelText: 'Content *',
                prefixIcon: Icon(Icons.format_align_left),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
              validator: (v) => ValidationHelper.validateMinLength(v, 10, 'Content'),
            ),
            const SizedBox(height: 16),
            
            // ✅ Author Field
            TextFormField(
              controller: _authorCtrl,
              decoration: InputDecoration(
                labelText: 'Author *',
                prefixIcon: const Icon(LucideIcons.user),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => ValidationHelper.validateRequired(v, 'Author'),
            ),
            const SizedBox(height: 24),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _savePost,
                icon: _isSaving 
                  ? const SizedBox(
                      width: 20, 
                      height: 20, 
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(LucideIcons.save),
                label: Text(_isSaving ? 'Saving...' : (isEdit ? 'Update Post' : 'Create Post')),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            if (isEdit && widget.post!.isEdited)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'Last edited: ${UIHelper.formatDateTime(widget.post!.updatedAt!)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
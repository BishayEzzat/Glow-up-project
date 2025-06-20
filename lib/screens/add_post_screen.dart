import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../api/posts_service.dart';
import '../cubit/feed_cubit.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../theme/app_theme.dart';

class AddPostScreen extends StatefulWidget {
  final int userId;

  const AddPostScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _caption;
  bool _loading = false;
  String? _error;
  final List<XFile> _mediaFiles = [];

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked != null && picked.isNotEmpty) {
      setState(() => _mediaFiles.addAll(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        title: SvgPicture.asset(
          'assets/second_logo.svg',
          height: 30,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                  labelText: 'Caption',
                ),
                onSaved: (v) => _caption = v,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter caption' : null,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.image),
                  label: const Text('Add Images'),
                  onPressed: _pickImages,
                ),
              ),
              if (_mediaFiles.isNotEmpty)
                SizedBox(
                  height: 80,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _mediaFiles
                        .map((file) => Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Image.file(
                                File(file.path),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ))
                        .toList(),
                  ),
                ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
              ],
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          setState(() {
                            _loading = true;
                            _error = null;
                          });
                          final service = PostsService();
                          final result = await service.addNewPost(
                            widget.userId,
                            _caption!,
                            _mediaFiles.map((f) => f.path).toList(),
                          );
                          setState(() => _loading = false);
                          if (result != null) {
                            // Refresh feed
                            if (context.mounted) {
                              context.read<FeedCubit>().refreshFeed();
                              Navigator.of(context).pop();
                            }
                          } else {
                            setState(() => _error = 'Failed to add post');
                          }
                        }
                      },
                      child: const Text('Post'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

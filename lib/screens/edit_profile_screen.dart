import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/profile_cubit.dart';
import '../api/profile_service.dart';
import '../models/feed_dto.dart';
import '../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final int userId;
  const EditProfileScreen({super.key, required this.userId});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _firstName, _lastName, _email, _phone, _address, _bio, _gender;
  bool _loading = false;
  String? _error;

  File? _profileImageFile;
  File? _coverImageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source, {bool isProfile = true}) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        if (isProfile) {
          _profileImageFile = File(pickedFile.path);
        } else {
          _coverImageFile = File(pickedFile.path);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      ProfileCubit(ProfileService())..fetchProfile(widget.userId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
          backgroundColor: AppTheme.surfaceColor,
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
        ),
        body: BlocListener<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state is ProfileUpdateSuccess) {
              setState(() {
                _loading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile updated successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            } else if (state is ProfileError) {
              setState(() {
                _loading = false;
                _error = state.message;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state is ProfileLoading && _loading == false) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is ProfileError && _loading == false) {
                return Center(child: Text(state.message));
              } else if (state is ProfileLoaded) {
                final profile = state.profile;
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              height: 200,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: (_coverImageFile != null
                                      ? FileImage(_coverImageFile!)
                                      : NetworkImage(fullImageUrl(profile.coverPic) ??
                                      'https://via.placeholder.com/800x300'))
                                  as ImageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.camera_alt,
                                  color: Colors.white),
                              onPressed: () => _pickImage(ImageSource.gallery,
                                  isProfile: false),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: 60,
                                backgroundImage: (_profileImageFile != null
                                    ? FileImage(_profileImageFile!)
                                    : NetworkImage(fullImageUrl(profile.profilePic) ??
                                    'https://via.placeholder.com/150'))
                                as ImageProvider,
                              ),
                              IconButton(
                                icon: const Icon(Icons.camera_alt,
                                    color: Colors.white),
                                onPressed: () => _pickImage(ImageSource.gallery,
                                    isProfile: true),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.firstName,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'First Name',
                          ),
                          onSaved: (v) => _firstName = v,
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Enter first name' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.lastName,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'Last Name',
                          ),
                          onSaved: (v) => _lastName = v,
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Enter last name' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.email,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'Email',
                          ),
                          onSaved: (v) => _email = v,
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Enter email' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.phone,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'Phone',
                          ),
                          onSaved: (v) => _phone = v,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.address,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'Address',
                          ),
                          onSaved: (v) => _address = v,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.bio,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'Bio',
                          ),
                          onSaved: (v) => _bio = v,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.gender,
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: AppTheme.surfaceColor,
                            labelText: 'Gender',
                          ),
                          onSaved: (v) => _gender = v,
                        ),
                        const SizedBox(height: 24),
                        if (_error != null) ...[
                          Text(_error!,
                              style: const TextStyle(color: Colors.red)),
                          const SizedBox(height: 8),
                        ],
                        _loading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              _formKey.currentState!.save();
                              setState(() {
                                _loading = true;
                                _error = null;
                              });
                              final data = <String, dynamic>{
                                'firstName': _firstName,
                                'lastName': _lastName,
                                'email': _email,
                                'phone': _phone,
                                'address': _address,
                                'bio': _bio,
                                'gender': _gender,
                              };

                              if (_profileImageFile != null) {
                                data['profileImage'] =
                                await MultipartFile.fromFile(
                                    _profileImageFile!.path);
                              }
                              if (_coverImageFile != null) {
                                data['coverImage'] =
                                await MultipartFile.fromFile(
                                    _coverImageFile!.path);
                              }

                              context
                                  .read<ProfileCubit>()
                                  .updateProfile(widget.userId, data);
                            }
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/profile_cubit.dart';
import '../api/profile_service.dart';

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

  @override
  Widget build(BuildContext context) {
    print('qqqqqqqqqqqqqqqqqqqqq');
    return BlocProvider(
      create: (_) => ProfileCubit(ProfileService())..fetchProfile(widget.userId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: const Text('Edit Profile', style: TextStyle(color: Color(0xFF939393))),
          backgroundColor: const Color(0xFF262424),
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
        ),
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
          },
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProfileError) {
              return Center(child: Text(state.message));
            } else if (state is ProfileLoaded) {
              final profile = state.profile;
              return Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        initialValue: profile.firstName,
                        decoration: const InputDecoration(labelText: 'First Name'),
                        onSaved: (v) => _firstName = v,
                        validator: (v) => v == null || v.isEmpty ? 'Enter first name' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.lastName,
                        decoration: const InputDecoration(labelText: 'Last Name'),
                        onSaved: (v) => _lastName = v,
                        validator: (v) => v == null || v.isEmpty ? 'Enter last name' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.email,
                        decoration: const InputDecoration(labelText: 'Email'),
                        onSaved: (v) => _email = v,
                        validator: (v) => v == null || v.isEmpty ? 'Enter email' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.phone,
                        decoration: const InputDecoration(labelText: 'Phone'),
                        onSaved: (v) => _phone = v,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.address,
                        decoration: const InputDecoration(labelText: 'Address'),
                        onSaved: (v) => _address = v,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.bio,
                        decoration: const InputDecoration(labelText: 'Bio'),
                        onSaved: (v) => _bio = v,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.gender,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        onSaved: (v) => _gender = v,
                      ),
                      const SizedBox(height: 24),
                      if (_error != null) ...[
                        Text(_error!, style: const TextStyle(color: Colors.red)),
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
                                  final data = {
                                    'firstName': _firstName,
                                    'lastName': _lastName,
                                    'email': _email,
                                    'phone': _phone,
                                    'address': _address,
                                    'bio': _bio,
                                    'gender': _gender,
                                  };
                                  await context.read<ProfileCubit>().updateProfile(widget.userId, data);
                                  setState(() => _loading = false);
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
    );
  }
} 
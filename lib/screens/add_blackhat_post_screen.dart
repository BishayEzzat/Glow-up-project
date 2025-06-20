import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/blackhat_cubit.dart';
import '../api/blackhat_service.dart';
import '../theme/app_theme.dart';

class AddBlackHatPostScreen extends StatefulWidget {
  final int userId;
  const AddBlackHatPostScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<AddBlackHatPostScreen> createState() => _AddBlackHatPostScreenState();
}

class _AddBlackHatPostScreenState extends State<AddBlackHatPostScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _caption;
  String? _category;
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BlackHatCubit(BlackHatService()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceColor,
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
        ),
        body: BlocConsumer<BlackHatCubit, BlackHatState>(
          listener: (context, state) {
            if (state is BlackHatLoaded) {
              Navigator.of(context).pop();
            }
          },
          builder: (context, state) {
            if (state is BlackHatLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is BlackHatError) {
              return Center(child: Text(state.message));
            }
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppTheme.surfaceColor,
                        labelText: 'Caption',
                      ),
                      onSaved: (v) => _caption = v,
                      validator: (v) => v == null || v.isEmpty ? 'Enter caption' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Category'),
                      onSaved: (v) => _category = v,
                      validator: (v) => v == null || v.isEmpty ? 'Enter category' : null,
                    ),
                    const SizedBox(height: 16),
                    // TODO: Add media picker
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
                                await context.read<BlackHatCubit>().addPost(widget.userId, _caption!, _category!);
                                setState(() => _loading = false);
                              }
                            },
                            child: const Text('Post'),
                          ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
} 
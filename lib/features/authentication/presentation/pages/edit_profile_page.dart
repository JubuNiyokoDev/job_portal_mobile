import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:floating_snackbar/floating_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:job_portal_mobile/config/routes/routes.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';
import 'package:job_portal_mobile/core/constants/api_urls.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_state.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/presentation/widgets/country_picker_bottom_sheet.dart';
import 'package:loading_icon_button/loading_icon_button.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  String? _phoneNumber;
  Country? _selectedCountry;
  final LoadingButtonController _btnController = LoadingButtonController();
  String? _selectedImagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    print('EditProfilePage: initState');
    final user =
        (context.read<AuthCubit>().state as AuthAuthenticated).userProfile!;
    _firstNameController = TextEditingController(text: user.firstName ?? '');
    _lastNameController = TextEditingController(text: user.lastName ?? '');
    _usernameController = TextEditingController(text: user.username);
    _emailController = TextEditingController(text: user.email ?? '');
    _phoneController = TextEditingController();
    _phoneNumber = user.phoneNumber;
    _selectedCountry = countries.firstWhere(
      (country) => user.phoneNumber?.startsWith(country.dialCode) ?? false,
      orElse: () => countries.first,
    );
    if (_phoneNumber != null &&
        _phoneNumber!.startsWith(_selectedCountry!.dialCode)) {
      _phoneController.text = _phoneNumber!.replaceFirst(
        _selectedCountry!.dialCode,
        '',
      );
    }
    print(
      'EditProfilePage: Selected country: ${_selectedCountry?.name}, dialCode: ${_selectedCountry?.dialCode}',
    );
  }

  @override
  void dispose() {
    print('EditProfilePage: dispose');
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    print('EditProfilePage: _pickImage');
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      final extension = pickedFile.path.split('.').last.toLowerCase();
      if (!['jpg', 'jpeg', 'png'].contains(extension)) {
        if (mounted) {
          print('EditProfilePage: Invalid image format');
          floatingSnackBar(
            message: "Veuillez sélectionner une image au format JPG ou PNG.",
            context: context,
            textStyle: const TextStyle(color: Colors.white),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          );
        }
        return;
      }
      setState(() {
        _selectedImagePath = pickedFile.path;
        print('EditProfilePage: Image selected: $_selectedImagePath');
      });
    }
  }

  Future<void> _saveProfile() async {
    print('EditProfilePage: _saveProfile');
    if (!_formKey.currentState!.validate()) {
      print('EditProfilePage: Form validation failed');
      return;
    }
    if (!mounted) return;
    _btnController.start();
    if (mounted) {
      floatingSnackBar(
        message: "Enregistrement en cours...",
        context: context,
        textStyle: const TextStyle(color: Colors.white),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 3),
      );
    }
    final authCubit = context.read<AuthCubit>();
    final state = authCubit.state;
    if (state is! AuthAuthenticated || state.userProfile == null) {
      if (!mounted) return;
      _btnController.error();
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _btnController.reset();
      if (mounted) {
        print('EditProfilePage: Session expired');
        floatingSnackBar(
          message: "Session expirée. Veuillez vous reconnecter.",
          context: context,
          textStyle: const TextStyle(color: Colors.white),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        );
      }
      return;
    }
    var updatedUserProfile = state.userProfile!.copyWith(
      email: _emailController.text,
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phoneNumber: _phoneNumber,
    );

    try {
      if (_selectedImagePath != null) {
        final imageFile = File(_selectedImagePath!);
        final fileSize = await imageFile.length();
        if (fileSize > 10 * 1024 * 1024) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            error: 'L\'image est trop volumineuse (limite : 10 Mo)',
            type: DioExceptionType.badResponse,
          );
        }
        print(
          'EditProfilePage: Uploading profile picture for ${updatedUserProfile.username}',
        );
        final completer = Completer<UserProfileEntity>();
        StreamSubscription? listener;
        listener = context.read<AuthCubit>().stream.listen((newState) {
          print('EditProfilePage: AuthCubit state: $newState');
          if (newState is AuthAuthenticated && newState.userProfile != null) {
            completer.complete(newState.userProfile!);
            listener?.cancel();
          } else if (newState is AuthError) {
            completer.completeError(Exception(newState.message));
            listener?.cancel();
          }
        });
        await authCubit.uploadProfilePicture(
          updatedUserProfile.username,
          imageFile,
        );
        final updatedProfile = await completer.future.timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Profile upload timed out'),
        );
        updatedUserProfile = updatedProfile.copyWith(
          profilePicture: updatedProfile.profilePicture,
        );
      }
      print(
        'EditProfilePage: Updating profile for ${updatedUserProfile.username}',
      );
      await authCubit.updateProfile(
        updatedUserProfile.username,
        updatedUserProfile,
      );
      if (!mounted) return;
      _btnController.success();
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _btnController.reset();
      print(
        'EditProfilePage: Profile updated, popping with updatedUserProfile',
      );
      Navigator.pop(context, updatedUserProfile); // Return updated profile
    } on DioException catch (e) {
      if (!mounted) return;
      String errorMessage;
      if (e.response?.statusCode == 401) {
        errorMessage = 'Session expirée. Veuillez vous reconnecter.';
        print(
          'EditProfilePage: 401 error during profile update: ${e.response?.data}',
        );
        await authCubit.refreshToken();
        if (authCubit.state is AuthAuthenticated) {
          try {
            if (_selectedImagePath != null) {
              final imageFile = File(_selectedImagePath!);
              final completer = Completer<UserProfileEntity>();
              StreamSubscription? listener;
              listener = context.read<AuthCubit>().stream.listen((newState) {
                print(
                  'EditProfilePage: AuthCubit state after refresh: $newState',
                );
                if (newState is AuthAuthenticated &&
                    newState.userProfile != null) {
                  completer.complete(newState.userProfile!);
                  listener?.cancel();
                } else if (newState is AuthError) {
                  completer.completeError(Exception(newState.message));
                  listener?.cancel();
                }
              });
              await authCubit.uploadProfilePicture(
                updatedUserProfile.username,
                imageFile,
              );
              final updatedProfile = await completer.future.timeout(
                const Duration(seconds: 10),
                onTimeout: () => throw Exception('Profile upload timed out'),
              );
              updatedUserProfile = updatedProfile.copyWith(
                profilePicture: updatedProfile.profilePicture,
              );
            }
            await authCubit.updateProfile(
              updatedUserProfile.username,
              updatedUserProfile,
            );
            if (!mounted) return;
            _btnController.success();
            await Future.delayed(const Duration(seconds: 1));
            if (!mounted) return;
            _btnController.reset();
            print(
              'EditProfilePage: Profile updated after refresh, popping with updatedUserProfile',
            );
            Navigator.pop(
              context,
              updatedUserProfile,
            ); // Return updated profile
            return;
          } catch (retryError) {
            errorMessage =
                'Échec de la réauthentification : ${retryError.toString()}';
          }
        } else {
          authCubit.logout();
        }
      } else if (e.response?.statusCode == 413) {
        errorMessage =
            'L\'image est trop volumineuse. Veuillez choisir une image de moins de 10 Mo.';
      } else if (e.response?.statusCode == 405) {
        errorMessage =
            'Erreur serveur : méthode non supportée. Contactez le support.';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Délai de connexion dépassé. Veuillez réessayer.';
      } else {
        errorMessage =
            'Échec de ${_selectedImagePath != null ? 'l\'upload de l\'image ou de la mise à jour' : 'la mise à jour'} du profil : ${e.response?.data['message'] ?? e.message ?? 'Erreur inconnue'}';
        print(
          'EditProfilePage: DioException during profile update: ${e.response?.data}',
        );
      }
      if (!mounted) return;
      _btnController.error();
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _btnController.reset();
      if (mounted) {
        print('EditProfilePage: Showing error snackbar: $errorMessage');
        floatingSnackBar(
          message: errorMessage,
          context: context,
          textStyle: const TextStyle(color: Colors.white),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      if (!mounted) return;
      print('EditProfilePage: Unexpected error during profile update: $e');
      _btnController.error();
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _btnController.reset();
      if (mounted) {
        floatingSnackBar(
          message:
              "Une erreur inattendue s'est produite : ${e.toString()}. Veuillez réessayer.",
          context: context,
          textStyle: const TextStyle(color: Colors.white),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  void _showCountryPicker(BuildContext context) {
    print('EditProfilePage: Showing country picker');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (bottomSheetContext) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: CountryPickerBottomSheet(
              onCountrySelected: (Country country) {
                print(
                  'EditProfilePage: Country selected: ${country.name}, dialCode: ${country.dialCode}',
                );
                setState(() {
                  _selectedCountry = country;
                  _phoneNumber = country.dialCode + _phoneController.text;
                });

                Navigator.pop(bottomSheetContext);
              },
            ),
          ),
    );
  }

  String _getProfilePictureUrl(String? profilePicture) {
    if (profilePicture == null) {
      print('EditProfilePage: Profile picture is null');
      return '';
    }
    if (profilePicture.startsWith('http')) {
      print(
        'EditProfilePage: Using absolute profile picture URL: $profilePicture',
      );
      return profilePicture;
    }
    final fullUrl = '${ApiUrls.accountsBaseUrl}$profilePicture';
    print('EditProfilePage: Constructed profile picture URL: $fullUrl');
    return fullUrl;
  }

  @override
  Widget build(BuildContext context) {
    print('EditProfilePage: build');
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        print('EditProfilePage: onPopInvoked, didPop: $didPop');
        if (!didPop) {
          print('EditProfilePage: Preventing pop');
        }
      },

      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.backgroundLight.withOpacity(0.9),
                    AppColors.cardBackground,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -100.h,
                    left: -100.w,
                    child: Container(
                      width: 300.w,
                      height: 300.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accent.withOpacity(0.2),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -50.h,
                    right: -50.w,
                    child: Container(
                      width: 200.w,
                      height: 200.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondary.withOpacity(0.2),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 200.h,
                    left: 50.w,
                    child: Container(
                      width: 150.w,
                      height: 150.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.pinkAccent.withOpacity(0.2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: BlocListener<AuthCubit, AuthState>(
                listener: (context, state) {
                  print('EditProfilePage: BlocListener state: $state');
                  if (state is AuthUnauthenticated) {
                    if (mounted) {
                      print(
                        'EditProfilePage: Navigating to login due to AuthUnauthenticated',
                      );
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    }
                  }
                },
                child: _buildContent(context.read<AuthCubit>().state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(AuthState state) {
    final user =
        (state is AuthAuthenticated && state.userProfile != null)
            ? state.userProfile!
            : UserProfileEntity(
              id: 0,
              username: _usernameController.text,
              email: _emailController.text,
              isRecruiter: false,
              firstName: _firstNameController.text,
              lastName: _lastNameController.text,
              profilePicture: null,
              isBanned: false,
              roles: null,
              phoneNumber: _phoneNumber,
              isAdmin: false,
            );
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  print('EditProfilePage: Back button pressed');
                  Navigator.pop(context);
                },
                color: AppColors.textPrimary,
              ),
              Text(
                'EDIT PROFILE',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          SizedBox(height: 20.h),
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50.r,
                  backgroundImage:
                      _selectedImagePath != null
                          ? FileImage(File(_selectedImagePath!))
                          : (user.profilePicture != null &&
                                  user.profilePicture!.isNotEmpty
                              ? NetworkImage(
                                _getProfilePictureUrl(user.profilePicture),
                              )
                              : const AssetImage(
                                'assets/images/job_portal.png',
                              )),

                  onBackgroundImageError: (exception, stackTrace) {
                    print(
                      'EditProfilePage: Failed to load profile picture: $exception',
                    );
                  },
                ),
                PositionEditIcon(onTap: _pickImage),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Form(
            key: _formKey,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              color: AppColors.cardBackground,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _firstNameController,
                      decoration: InputDecoration(
                        labelText: 'First Name',
                        prefixIcon: Icon(
                          Icons.person,
                          size: 20.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      validator:
                          (value) =>
                              value!.isEmpty ? 'First Name is required' : null,
                    ),
                    SizedBox(height: 10.h),
                    TextFormField(
                      controller: _lastNameController,
                      decoration: InputDecoration(
                        labelText: 'Last Name',
                        prefixIcon: Icon(
                          Icons.person,
                          size: 20.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      validator:
                          (value) =>
                              value!.isEmpty ? 'Last Name is required' : null,
                    ),
                    SizedBox(height: 10.h),
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.person,
                          size: 20.sp,
                          color: AppColors.error,
                        ),
                        filled: true,
                        fillColor: AppColors.secondary,
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      readOnly: true,
                      validator:
                          (value) =>
                              value!.isEmpty ? 'Username is required' : null,
                    ),
                    SizedBox(height: 10.h),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(
                          Icons.email,
                          size: 20.sp,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.verified),
                          onPressed: () {},
                          color: AppColors.primary,
                        ),
                      ),
                      validator:
                          (value) =>
                              value!.isEmpty ? 'Email is required' : null,
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _showCountryPicker(context),

                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.textSecondary,
                              ),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  _selectedCountry?.flag ??
                                      countries.first.flag,
                                  style: TextStyle(fontSize: 20.sp),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  _selectedCountry?.dialCode ??
                                      countries.first.dialCode,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: TextFormField(
                            controller: _phoneController,
                            decoration: InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(
                                Icons.phone,
                                size: 20.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            keyboardType: TextInputType.phone,
                            onChanged: (value) {
                              setState(() {
                                _phoneNumber =
                                    (_selectedCountry?.dialCode ??
                                        countries.first.dialCode) +
                                    value;
                                print(
                                  'EditProfilePage: Phone number updated: $_phoneNumber',
                                );
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Phone number is required';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Center(
                      child: LoadingButton(
                        primaryColor: AppColors.secondary,
                        iconColor: Colors.white,
                        successColor: AppColors.secondary,
                        errorColor: AppColors.error,
                        successIcon: HugeIcons.strokeRoundedTextCheck,
                        failedIcon: HugeIcons.strokeRoundedAccess,
                        iconData: HugeIcons.strokeRoundedSaveEnergy01,
                        child: Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                        onPressed: _saveProfile,
                        controller: _btnController,
                        borderRadius: 12.r,
                        loaderSize: 24.w,
                        duration: const Duration(seconds: 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PositionEditIcon extends StatelessWidget {
  final VoidCallback onTap;

  const PositionEditIcon({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      right: 0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(4.r),
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.edit, color: Colors.white, size: 16),
        ),
      ),
    );
  }
}

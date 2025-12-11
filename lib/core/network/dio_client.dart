import 'package:dio/dio.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/refresh_token_use_case.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  final Dio _dio;
  final RefreshTokenUseCase _refreshTokenUseCase = sl<RefreshTokenUseCase>();
  static const int _maxRetries = 3;

  DioClient() : _dio = Dio() {
    _dio.options
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 10)
      ..sendTimeout = const Duration(seconds: 10);

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Bypass for auth endpoints
          if (options.path.contains('/login') ||
              options.path.contains('/refresh') ||
              options.path.contains('/signup')) {
            return handler.next(options);
          }

          final prefs = await SharedPreferences.getInstance();
          final accessToken = prefs.getString('access_token');
          if (accessToken != null) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          } else {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'No access token available',
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: 401,
                  statusMessage: 'No access token',
                ),
              ),
            );
          }
          return handler.next(options);
        },
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          final options = error.requestOptions;
          int retryCount = options.extra["retryCount"] ?? 0;

          // Si 401, essayer refresh token (max 3 fois)
          if (error.response?.statusCode == 401 && retryCount < _maxRetries) {
            final prefs = await SharedPreferences.getInstance();
            final refreshToken = prefs.getString('refreshToken');
            final isRefreshRequest = options.path.contains('/refresh');

            // Ne jamais retry une requête refresh elle-même
            if (refreshToken != null && !isRefreshRequest) {
              options.extra["retryCount"] = retryCount + 1;

              final result = await _refreshTokenUseCase.call(
                param: refreshToken,
              );

              return result.fold(
                (refreshError) {
                  // Échec du refresh, on déconnecte l'utilisateur
                  prefs.remove('access_token');
                  prefs.remove('refreshToken');
                  sl<AuthCubit>().logout();

                  return handler.reject(
                    DioException(
                      requestOptions: options,
                      response: Response(
                        requestOptions: options,
                        statusCode: 401,
                        statusMessage: 'Refresh token invalid or expired',
                      ),
                      error: 'Refresh token failed: ${refreshError.message}',
                    ),
                  );
                },
                (authResponse) async {
                  // Succès du refresh, on sauvegarde les nouveaux tokens
                  await prefs.setString(
                    'access_token',
                    authResponse.accessToken,
                  );
                  await prefs.setString(
                    'refreshToken',
                    authResponse.refreshToken,
                  );

                  // Prépare les options pour retry avec nouveau token
                  final newOptions = Options(
                    method: options.method,
                    headers: Map<String, dynamic>.from(
                      options.headers,
                    )..['Authorization'] = 'Bearer ${authResponse.accessToken}',
                    extra: Map<String, dynamic>.from(options.extra)..remove(
                      "retryCount",
                    ), // reset retryCount sur nouvelle tentative
                    responseType: options.responseType,
                    contentType: options.contentType,
                    followRedirects: options.followRedirects,
                    listFormat: options.listFormat,
                    maxRedirects: options.maxRedirects,
                    receiveDataWhenStatusError:
                        options.receiveDataWhenStatusError,
                    receiveTimeout: options.receiveTimeout,
                    sendTimeout: options.sendTimeout,
                    validateStatus: options.validateStatus,
                  );

                  try {
                    final response = await _dio.request(
                      options.path,
                      data: options.data,
                      queryParameters: options.queryParameters,
                      options: newOptions,
                    );
                    return handler.resolve(response);
                  } catch (e) {
                    return handler.reject(
                      DioException(
                        requestOptions: options,
                        error: 'Retry failed after refresh: $e',
                        type: DioExceptionType.unknown,
                      ),
                    );
                  }
                },
              );
            } else {
              // Pas de refresh token ou requête refresh elle-même : on rejette
              return handler.reject(error);
            }
          }

          // Si on dépasse max retry, rejette aussi
          if (retryCount >= _maxRetries) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 401,
                  statusMessage: 'Maximum retry attempts reached',
                ),
                error: 'Max retries reached',
              ),
            );
          }

          // Erreurs autres que 401 ou sans retry possible : passe l’erreur
          return handler.next(error);
        },
      ),
    );
  }

  Future<Response> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      url,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.post(
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> put(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.put(
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> delete(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.delete(
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> patch(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.patch(
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }
}

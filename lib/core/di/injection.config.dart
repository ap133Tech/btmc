// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/auth/data/datasources/auth_local_data_source.dart'
    as _i852;
import '../../features/auth/data/datasources/auth_remote_data_source.dart'
    as _i107;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/usecases/check_auth_status.dart' as _i643;
import '../../features/auth/domain/usecases/get_cached_role.dart' as _i124;
import '../../features/auth/domain/usecases/logout.dart' as _i597;
import '../../features/auth/domain/usecases/request_otp.dart' as _i474;
import '../../features/auth/domain/usecases/verify_otp.dart' as _i975;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/device/data/datasources/device_remote_data_source.dart'
    as _i640;
import '../../features/device/data/repositories/device_repository_impl.dart'
    as _i740;
import '../../features/device/domain/repositories/device_repository.dart'
    as _i985;
import '../../features/device/domain/usecases/register_device_token.dart'
    as _i566;
import '../../features/device/domain/usecases/remove_device_token.dart'
    as _i883;
import '../../features/duty/data/datasources/duty_remote_data_source.dart'
    as _i636;
import '../../features/duty/data/repositories/duty_repository_impl.dart'
    as _i673;
import '../../features/duty/domain/repositories/duty_repository.dart' as _i582;
import '../../features/duty/domain/usecases/get_assignments.dart' as _i1041;
import '../../features/duty/presentation/bloc/duty_bloc.dart' as _i187;
import '../../features/finance/data/datasources/finance_remote_data_source.dart'
    as _i737;
import '../../features/finance/data/repositories/finance_repository_impl.dart'
    as _i250;
import '../../features/finance/domain/repositories/finance_repository.dart'
    as _i137;
import '../../features/finance/domain/usecases/get_expense_types.dart' as _i475;
import '../../features/finance/domain/usecases/submit_cash.dart' as _i187;
import '../../features/finance/domain/usecases/submit_expense.dart' as _i612;
import '../../features/finance/domain/usecases/update_cash.dart' as _i7;
import '../../features/finance/domain/usecases/update_expense.dart' as _i1037;
import '../../features/finance/presentation/bloc/finance_bloc.dart' as _i872;
import '../../features/language/data/datasources/language_local_data_source.dart'
    as _i654;
import '../../features/language/data/repositories/language_repository_impl.dart'
    as _i223;
import '../../features/language/domain/repositories/language_repository.dart'
    as _i974;
import '../../features/language/domain/usecases/get_language.dart' as _i990;
import '../../features/language/domain/usecases/set_language.dart' as _i199;
import '../../features/language/presentation/bloc/language_cubit.dart' as _i816;
import '../../features/leaves/data/datasources/leaves_remote_data_source.dart'
    as _i272;
import '../../features/leaves/data/repositories/leaves_repository_impl.dart'
    as _i68;
import '../../features/leaves/domain/repositories/leaves_repository.dart'
    as _i413;
import '../../features/leaves/domain/usecases/apply_leave.dart' as _i586;
import '../../features/leaves/domain/usecases/get_leaves.dart' as _i516;
import '../../features/leaves/presentation/bloc/leaves_bloc.dart' as _i415;
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart'
    as _i951;
import '../../features/notifications/data/repositories/notifications_repository_impl.dart'
    as _i201;
import '../../features/notifications/domain/repositories/notifications_repository.dart'
    as _i563;
import '../../features/notifications/domain/usecases/get_notifications.dart'
    as _i163;
import '../../features/notifications/domain/usecases/get_unread_count.dart'
    as _i249;
import '../../features/notifications/domain/usecases/mark_all_notifications_read.dart'
    as _i852;
import '../../features/notifications/domain/usecases/mark_notification_read.dart'
    as _i29;
import '../../features/notifications/presentation/bloc/notifications_bloc.dart'
    as _i1041;
import '../../features/profile/data/datasources/profile_remote_data_source.dart'
    as _i847;
import '../../features/profile/data/repositories/profile_repository_impl.dart'
    as _i334;
import '../../features/profile/domain/repositories/profile_repository.dart'
    as _i894;
import '../../features/profile/domain/usecases/delete_profile_document.dart'
    as _i479;
import '../../features/profile/domain/usecases/get_profile.dart' as _i72;
import '../../features/profile/domain/usecases/update_profile.dart' as _i78;
import '../../features/profile/domain/usecases/upload_profile_document.dart'
    as _i892;
import '../../features/profile/presentation/bloc/profile_bloc.dart' as _i469;
import '../../features/reports/data/datasources/reports_remote_data_source.dart'
    as _i673;
import '../../features/reports/data/repositories/reports_repository_impl.dart'
    as _i227;
import '../../features/reports/domain/repositories/reports_repository.dart'
    as _i808;
import '../../features/reports/domain/usecases/get_daily_cash_reports.dart'
    as _i657;
import '../../features/reports/presentation/bloc/reports_bloc.dart' as _i554;
import '../../features/tickets/data/datasources/tickets_remote_data_source.dart'
    as _i116;
import '../../features/tickets/data/repositories/tickets_repository_impl.dart'
    as _i736;
import '../../features/tickets/domain/repositories/tickets_repository.dart'
    as _i1049;
import '../../features/tickets/domain/usecases/get_ticket_issuances.dart'
    as _i553;
import '../../features/tickets/presentation/bloc/tickets_bloc.dart' as _i755;
import '../navigation/app_navigator.dart' as _i397;
import '../network/auth_event_bus.dart' as _i702;
import '../network/auth_interceptor.dart' as _i908;
import '../network/basic_auth_interceptor.dart' as _i909;
import '../network/network_module.dart' as _i200;
import '../storage/prefs_storage.dart' as _i223;
import '../storage/secure_storage.dart' as _i619;
import '../storage/storage_module.dart' as _i699;
import '../theme/theme_cubit.dart' as _i611;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final storageModule = _$StorageModule();
    final networkModule = _$NetworkModule();
    gh.factory<_i909.BasicAuthInterceptor>(() => _i909.BasicAuthInterceptor());
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => storageModule.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i397.AppNavigator>(() => _i397.AppNavigator());
    gh.lazySingleton<_i702.AuthEventBus>(
      () => _i702.AuthEventBus(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => networkModule.secureStorage,
    );
    gh.lazySingleton<_i619.SecureStorage>(
      () => _i619.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i223.PrefsStorage>(
      () => _i223.PrefsStorage(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i908.AuthInterceptor>(
      () => _i908.AuthInterceptor(
        gh<_i619.SecureStorage>(),
        gh<_i702.AuthEventBus>(),
      ),
    );
    gh.factory<_i852.AuthLocalDataSource>(
      () => _i852.AuthLocalDataSourceImpl(gh<_i619.SecureStorage>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i909.BasicAuthInterceptor>(),
        gh<_i908.AuthInterceptor>(),
      ),
    );
    gh.factory<_i847.ProfileRemoteDataSource>(
      () => _i847.ProfileRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i737.FinanceRemoteDataSource>(
      () => _i737.FinanceRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i951.NotificationsRemoteDataSource>(
      () => _i951.NotificationsRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i636.DutyRemoteDataSource>(
      () => _i636.DutyRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i107.AuthRemoteDataSource>(
      () => _i107.AuthRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i611.ThemeCubit>(
      () => _i611.ThemeCubit(gh<_i223.PrefsStorage>()),
    );
    gh.factory<_i673.ReportsRemoteDataSource>(
      () => _i673.ReportsRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i654.LanguageLocalDataSource>(
      () => _i654.LanguageLocalDataSourceImpl(gh<_i223.PrefsStorage>()),
    );
    gh.factory<_i272.LeavesRemoteDataSource>(
      () => _i272.LeavesRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i116.TicketsRemoteDataSource>(
      () => _i116.TicketsRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i1049.TicketsRepository>(
      () => _i736.TicketsRepositoryImpl(gh<_i116.TicketsRemoteDataSource>()),
    );
    gh.factory<_i640.DeviceRemoteDataSource>(
      () => _i640.DeviceRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i808.ReportsRepository>(
      () => _i227.ReportsRepositoryImpl(gh<_i673.ReportsRemoteDataSource>()),
    );
    gh.factory<_i894.ProfileRepository>(
      () => _i334.ProfileRepositoryImpl(gh<_i847.ProfileRemoteDataSource>()),
    );
    gh.factory<_i974.LanguageRepository>(
      () => _i223.LanguageRepositoryImpl(gh<_i654.LanguageLocalDataSource>()),
    );
    gh.factory<_i563.NotificationsRepository>(
      () => _i201.NotificationsRepositoryImpl(
        gh<_i951.NotificationsRemoteDataSource>(),
      ),
    );
    gh.factory<_i985.DeviceRepository>(
      () => _i740.DeviceRepositoryImpl(gh<_i640.DeviceRemoteDataSource>()),
    );
    gh.factory<_i582.DutyRepository>(
      () => _i673.DutyRepositoryImpl(gh<_i636.DutyRemoteDataSource>()),
    );
    gh.factory<_i137.FinanceRepository>(
      () => _i250.FinanceRepositoryImpl(gh<_i737.FinanceRemoteDataSource>()),
    );
    gh.factory<_i787.AuthRepository>(
      () => _i153.AuthRepositoryImpl(
        gh<_i107.AuthRemoteDataSource>(),
        gh<_i852.AuthLocalDataSource>(),
      ),
    );
    gh.factory<_i163.GetNotifications>(
      () => _i163.GetNotifications(gh<_i563.NotificationsRepository>()),
    );
    gh.factory<_i249.GetUnreadCount>(
      () => _i249.GetUnreadCount(gh<_i563.NotificationsRepository>()),
    );
    gh.factory<_i852.MarkAllNotificationsRead>(
      () => _i852.MarkAllNotificationsRead(gh<_i563.NotificationsRepository>()),
    );
    gh.factory<_i29.MarkNotificationRead>(
      () => _i29.MarkNotificationRead(gh<_i563.NotificationsRepository>()),
    );
    gh.factory<_i413.LeavesRepository>(
      () => _i68.LeavesRepositoryImpl(gh<_i272.LeavesRemoteDataSource>()),
    );
    gh.factory<_i657.GetDailyCashReports>(
      () => _i657.GetDailyCashReports(gh<_i808.ReportsRepository>()),
    );
    gh.factory<_i479.DeleteProfileDocument>(
      () => _i479.DeleteProfileDocument(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i72.GetProfile>(
      () => _i72.GetProfile(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i78.UpdateProfile>(
      () => _i78.UpdateProfile(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i892.UploadProfileDocument>(
      () => _i892.UploadProfileDocument(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i1041.GetAssignments>(
      () => _i1041.GetAssignments(gh<_i582.DutyRepository>()),
    );
    gh.factory<_i586.ApplyLeave>(
      () => _i586.ApplyLeave(gh<_i413.LeavesRepository>()),
    );
    gh.factory<_i516.GetLeaves>(
      () => _i516.GetLeaves(gh<_i413.LeavesRepository>()),
    );
    gh.factory<_i553.GetTicketIssuances>(
      () => _i553.GetTicketIssuances(gh<_i1049.TicketsRepository>()),
    );
    gh.factory<_i990.GetLanguage>(
      () => _i990.GetLanguage(gh<_i974.LanguageRepository>()),
    );
    gh.factory<_i199.SetLanguage>(
      () => _i199.SetLanguage(gh<_i974.LanguageRepository>()),
    );
    gh.factory<_i643.CheckAuthStatus>(
      () => _i643.CheckAuthStatus(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i124.GetCachedRole>(
      () => _i124.GetCachedRole(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i597.Logout>(() => _i597.Logout(gh<_i787.AuthRepository>()));
    gh.factory<_i474.RequestOtp>(
      () => _i474.RequestOtp(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i975.VerifyOtp>(
      () => _i975.VerifyOtp(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i475.GetExpenseTypes>(
      () => _i475.GetExpenseTypes(gh<_i137.FinanceRepository>()),
    );
    gh.factory<_i187.SubmitCash>(
      () => _i187.SubmitCash(gh<_i137.FinanceRepository>()),
    );
    gh.factory<_i612.SubmitExpense>(
      () => _i612.SubmitExpense(gh<_i137.FinanceRepository>()),
    );
    gh.factory<_i7.UpdateCash>(
      () => _i7.UpdateCash(gh<_i137.FinanceRepository>()),
    );
    gh.factory<_i1037.UpdateExpense>(
      () => _i1037.UpdateExpense(gh<_i137.FinanceRepository>()),
    );
    gh.factory<_i415.LeavesBloc>(
      () => _i415.LeavesBloc(gh<_i516.GetLeaves>(), gh<_i586.ApplyLeave>()),
    );
    gh.factory<_i1041.NotificationsBloc>(
      () => _i1041.NotificationsBloc(
        gh<_i163.GetNotifications>(),
        gh<_i29.MarkNotificationRead>(),
        gh<_i249.GetUnreadCount>(),
        gh<_i852.MarkAllNotificationsRead>(),
      ),
    );
    gh.factory<_i187.DutyBloc>(
      () => _i187.DutyBloc(gh<_i1041.GetAssignments>()),
    );
    gh.factory<_i566.RegisterDeviceToken>(
      () => _i566.RegisterDeviceToken(gh<_i985.DeviceRepository>()),
    );
    gh.factory<_i883.RemoveDeviceToken>(
      () => _i883.RemoveDeviceToken(gh<_i985.DeviceRepository>()),
    );
    gh.factory<_i797.AuthBloc>(
      () => _i797.AuthBloc(
        gh<_i474.RequestOtp>(),
        gh<_i975.VerifyOtp>(),
        gh<_i597.Logout>(),
        gh<_i643.CheckAuthStatus>(),
        gh<_i883.RemoveDeviceToken>(),
        gh<_i124.GetCachedRole>(),
      ),
    );
    gh.factory<_i872.FinanceBloc>(
      () => _i872.FinanceBloc(
        gh<_i475.GetExpenseTypes>(),
        gh<_i612.SubmitExpense>(),
        gh<_i1037.UpdateExpense>(),
        gh<_i187.SubmitCash>(),
        gh<_i7.UpdateCash>(),
      ),
    );
    gh.lazySingleton<_i816.LanguageCubit>(
      () =>
          _i816.LanguageCubit(gh<_i990.GetLanguage>(), gh<_i199.SetLanguage>()),
    );
    gh.factory<_i554.ReportsBloc>(
      () => _i554.ReportsBloc(gh<_i657.GetDailyCashReports>()),
    );
    gh.factory<_i755.TicketsBloc>(
      () => _i755.TicketsBloc(gh<_i553.GetTicketIssuances>()),
    );
    gh.factory<_i469.ProfileBloc>(
      () => _i469.ProfileBloc(
        gh<_i72.GetProfile>(),
        gh<_i78.UpdateProfile>(),
        gh<_i479.DeleteProfileDocument>(),
        gh<_i892.UploadProfileDocument>(),
      ),
    );
    return this;
  }
}

class _$StorageModule extends _i699.StorageModule {}

class _$NetworkModule extends _i200.NetworkModule {}

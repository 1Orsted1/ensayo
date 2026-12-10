// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:clock/clock.dart' as _i454;
import 'package:drift/backends.dart' as _i883;
import 'package:firebase_analytics/firebase_analytics.dart' as _i398;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import 'application/logs/logs_bloc.dart' as _i61;
import 'application/logs/session_log_detail_bloc.dart' as _i760;
import 'application/metrics/metrics_cubit.dart' as _i600;
import 'application/plan/plan_bloc.dart' as _i37;
import 'application/progress/progress_bloc.dart' as _i622;
import 'application/session/session_bloc.dart' as _i297;
import 'application/theme/theme_cubit.dart' as _i309;
import 'domain/metrics/i_metrics_data_source.dart' as _i864;
import 'domain/metrics/i_metrics_facade.dart' as _i159;
import 'domain/plan/i_plan_data_source.dart' as _i281;
import 'domain/plan/i_plan_facade.dart' as _i670;
import 'domain/session/i_session_data_source.dart' as _i1004;
import 'domain/session/i_session_facade.dart' as _i445;
import 'domain/theme/i_personalized_theme.dart' as _i130;
import 'infra/app_database.dart' as _i437;
import 'infra/metrics/metrics_data_source_imp.dart' as _i825;
import 'infra/metrics/metrics_facade_imp.dart' as _i846;
import 'infra/plan/plan_data_source_imp.dart' as _i696;
import 'infra/plan/plan_facade_imp.dart' as _i610;
import 'infra/register_module.dart' as _i761;
import 'infra/session/session_data_source_imp.dart' as _i33;
import 'infra/session/session_facade_imp.dart' as _i729;
import 'presentation/theme/ensayo_theme_dark.dart' as _i213;
import 'presentation/theme/ensayo_theme_light.dart' as _i553;

const String _dev = 'dev';
const String _prod = 'prod';
const String _test = 'test';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i309.ThemeCubit>(() => _i309.ThemeCubit());
    gh.lazySingleton<_i454.Clock>(() => registerModule.clock);
    gh.lazySingleton<_i398.FirebaseAnalytics>(
      () => registerModule.getAnalitics(),
    );
    gh.factory<_i130.IPersonalizedTheme>(
      () => _i553.EnsayoThemeLight(),
      instanceName: 'light',
    );
    await gh.lazySingletonAsync<_i883.QueryExecutor>(
      () => registerModule.databaseExecutor,
      registerFor: {_dev, _prod},
      preResolve: true,
    );
    gh.factory<_i130.IPersonalizedTheme>(
      () => _i213.EnsayoThemeDark(),
      instanceName: 'dark',
    );
    await gh.lazySingletonAsync<_i883.QueryExecutor>(
      () => registerModule.databaseExecutorTest,
      registerFor: {_test},
      preResolve: true,
    );
    gh.lazySingleton<_i437.AppDatabase>(
      () => registerModule.database(gh<_i883.QueryExecutor>()),
    );
    gh.factory<_i281.IPlanDataSource>(
      () => _i696.PlanDataSourceImp(dataBase: gh<_i437.AppDatabase>()),
    );
    gh.factory<_i864.IMetricsDataSource>(
      () => _i825.MetricsDataSourceImp(dataBase: gh<_i437.AppDatabase>()),
    );
    gh.factory<_i670.IPlanFacade>(
      () => _i610.PlanFacadeImp(planDataSource: gh<_i281.IPlanDataSource>()),
    );
    gh.factory<_i1004.ISessionDataSource>(
      () => _i33.SessionDataSourceImp(dataBase: gh<_i437.AppDatabase>()),
    );
    gh.factory<_i159.IMetricsFacade>(
      () => _i846.MetricsFacadeImp(
        metricsDataSource: gh<_i864.IMetricsDataSource>(),
      ),
    );
    gh.factory<_i37.PlanBloc>(() => _i37.PlanBloc(gh<_i670.IPlanFacade>()));
    gh.factory<_i445.ISessionFacade>(
      () => _i729.SessionFacadeImp(
        sessionDataSource: gh<_i1004.ISessionDataSource>(),
      ),
    );
    gh.lazySingleton<_i600.MetricsCubit>(
      () => _i600.MetricsCubit(
        gh<_i159.IMetricsFacade>(),
        gh<_i445.ISessionFacade>(),
        gh<_i454.Clock>(),
      ),
    );
    gh.factory<_i622.ProgressBloc>(
      () => _i622.ProgressBloc(
        gh<_i445.ISessionFacade>(),
        gh<_i159.IMetricsFacade>(),
        gh<_i454.Clock>(),
      ),
    );
    gh.factory<_i297.SessionBloc>(
      () => _i297.SessionBloc(
        gh<_i445.ISessionFacade>(),
        gh<_i670.IPlanFacade>(),
        gh<_i454.Clock>(),
      ),
    );
    gh.factory<_i61.LogsBloc>(() => _i61.LogsBloc(gh<_i445.ISessionFacade>()));
    gh.factory<_i760.SessionLogDetailBloc>(
      () => _i760.SessionLogDetailBloc(gh<_i445.ISessionFacade>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i761.RegisterModule {}

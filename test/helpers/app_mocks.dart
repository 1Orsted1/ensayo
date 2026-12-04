import 'package:ensayo/domain/metrics/i_metrics_facade.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:mockito/annotations.dart';

export 'app_mocks.mocks.dart';

/// Only here to carry the annotation; never called.
@GenerateNiceMocks([MockSpec<IMetricsFacade>(), MockSpec<FirebaseAnalytics>()])
void appMocks() {}

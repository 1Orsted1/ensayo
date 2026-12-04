import 'package:ensayo/domain/session/i_session_facade.dart';
import 'package:mockito/annotations.dart';

export 'session_mocks.mocks.dart';

/// Only here to carry the annotation; never called.
@GenerateNiceMocks([MockSpec<ISessionFacade>()])
void sessionMocks() {}

/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:http/http.dart' as _i85jenna;
import 'package:sabhasetu_client/src/protocol/greetings/greeting.dart'
    as _idt92wuy;
import 'package:sabhasetu_client/src/protocol/rooms/caption.dart' as _idmj1fml;
import 'package:sabhasetu_client/src/protocol/rooms/caption_line.dart'
    as _ihod32yy;
import 'package:sabhasetu_client/src/protocol/rooms/question.dart' as _irnkrccg;
import 'package:sabhasetu_client/src/protocol/rooms/quiz_question.dart'
    as _ir1kx2h2;
import 'package:sabhasetu_client/src/protocol/rooms/quiz_stats.dart'
    as _i2ffj74j;
import 'package:sabhasetu_client/src/protocol/rooms/reaction.dart' as _ii7ktcr2;
import 'package:sabhasetu_client/src/protocol/rooms/room.dart' as _icakngu7;
import 'package:sabhasetu_client/src/protocol/rooms/roster.dart' as _i2c9ufxq;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_idt92wuy.Greeting> hello(String name) =>
      caller.callServerEndpoint<_idt92wuy.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

/// Live rooms: a speaker opens one, listeners join with its 4-digit code and
/// receive every line the speaker says, in the language they picked.
/// {@category Endpoint}
class EndpointRoom extends _isc.EndpointRef {
  EndpointRoom(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'room';

  /// Languages listeners can choose, as code -> display name.
  _ida.Future<Map<String, String>> languages() =>
      caller.callServerEndpoint<Map<String, String>>(
        'room',
        'languages',
        {},
      );

  /// Opens a new live room and returns it with a fresh join code.
  _ida.Future<_icakngu7.Room> createRoom(
    String title,
    String speakerLanguage,
  ) => caller.callServerEndpoint<_icakngu7.Room>(
    'room',
    'createRoom',
    {
      'title': title,
      'speakerLanguage': speakerLanguage,
    },
  );

  /// Finds a live room by its join code, or returns null.
  _ida.Future<_icakngu7.Room?> joinRoom(String code) =>
      caller.callServerEndpoint<_icakngu7.Room?>(
        'room',
        'joinRoom',
        {'code': code},
      );

  /// Adds one line the speaker said and pushes it to every listener.
  _ida.Future<_ihod32yy.CaptionLine> sendLine(
    String code,
    String text,
  ) => caller.callServerEndpoint<_ihod32yy.CaptionLine>(
    'room',
    'sendLine',
    {
      'code': code,
      'text': text,
    },
  );

  /// Whether Gnani voice and translation are switched on for this server.
  _ida.Future<bool> voiceEnabled() => caller.callServerEndpoint<bool>(
    'room',
    'voiceEnabled',
    {},
  );

  /// Takes a short WAV clip of the speaker (30 seconds or less), turns it into
  /// text with Gnani and sends it like a typed line. Returns null if the clip
  /// had no speech in it.
  _ida.Future<_ihod32yy.CaptionLine?> sendAudio(
    String code,
    _idt.ByteData wav,
  ) => caller.callServerEndpoint<_ihod32yy.CaptionLine?>(
    'room',
    'sendAudio',
    {
      'code': code,
      'wav': wav,
    },
  );

  /// Returns line [seq] of a room spoken aloud in [language], as MP3 bytes.
  _ida.Future<_idt.ByteData> speak(
    String code,
    int seq,
    String language,
  ) => caller.callServerEndpoint<_idt.ByteData>(
    'room',
    'speak',
    {
      'code': code,
      'seq': seq,
      'language': language,
    },
  );

  /// Joins the room's people list as [name] and streams the list whenever
  /// someone joins, leaves or starts speaking. Leaving the stream leaves the
  /// room.
  _ida.Stream<_i2c9ufxq.Roster> presence(
    String code,
    String id,
    String name,
    String role,
    String language,
  ) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i2c9ufxq.Roster>,
        _i2c9ufxq.Roster
      >(
        'room',
        'presence',
        {
          'code': code,
          'id': id,
          'name': name,
          'role': role,
          'language': language,
        },
        {},
      );

  /// Turns the green "speaking" ring on or off for participant [id].
  _ida.Future<void> setSpeaking(
    String code,
    String id,
    bool speaking,
  ) => caller.callServerEndpoint<void>(
    'room',
    'setSpeaking',
    {
      'code': code,
      'id': id,
      'speaking': speaking,
    },
  );

  /// A listener asks the speaker a question by typing it. It reaches the
  /// speaker in the speaker's language.
  _ida.Future<void> askQuestion(
    String code,
    String name,
    String language,
    String text,
  ) => caller.callServerEndpoint<void>(
    'room',
    'askQuestion',
    {
      'code': code,
      'name': name,
      'language': language,
      'text': text,
    },
  );

  /// A listener asks a question by voice (a short WAV, 30 s or less).
  /// Returns what was heard, or an empty string if nothing was.
  _ida.Future<String> askQuestionByVoice(
    String code,
    String name,
    String language,
    _idt.ByteData wav,
  ) => caller.callServerEndpoint<String>(
    'room',
    'askQuestionByVoice',
    {
      'code': code,
      'name': name,
      'language': language,
      'wav': wav,
    },
  );

  /// Streams every question for the speaker: earlier ones first, then live.
  _ida.Stream<_irnkrccg.Question> questions(String code) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_irnkrccg.Question>,
        _irnkrccg.Question
      >(
        'room',
        'questions',
        {'code': code},
        {},
      );

  /// Sends a quick emoji reaction to everyone in the room.
  _ida.Future<void> react(
    String code,
    String name,
    String emoji,
  ) => caller.callServerEndpoint<void>(
    'room',
    'react',
    {
      'code': code,
      'name': name,
      'emoji': emoji,
    },
  );

  /// Streams reactions as they happen.
  _ida.Stream<_ii7ktcr2.Reaction> reactions(String code) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_ii7ktcr2.Reaction>,
        _ii7ktcr2.Reaction
      >(
        'room',
        'reactions',
        {'code': code},
        {},
      );

  /// The whole talk in [language], oldest line first. Works after the talk
  /// has ended too, so people can download it later.
  _ida.Future<List<_idmj1fml.Caption>> transcript(
    String code,
    String language,
  ) => caller.callServerEndpoint<List<_idmj1fml.Caption>>(
    'room',
    'transcript',
    {
      'code': code,
      'language': language,
    },
  );

  /// A few key points of the talk in [language].
  _ida.Future<String> summary(
    String code,
    String language,
  ) => caller.callServerEndpoint<String>(
    'room',
    'summary',
    {
      'code': code,
      'language': language,
    },
  );

  /// Three simple multiple-choice questions about the seminar so far, in
  /// [language]. Everyone gets the same questions and answers.
  _ida.Future<List<_ir1kx2h2.QuizQuestion>> quiz(
    String code,
    String language,
  ) => caller.callServerEndpoint<List<_ir1kx2h2.QuizQuestion>>(
    'room',
    'quiz',
    {
      'code': code,
      'language': language,
    },
  );

  /// Saves one farmer's quiz score and tells the expert the new average.
  _ida.Future<void> submitQuiz(
    String code,
    String id,
    int correct,
    int total,
  ) => caller.callServerEndpoint<void>(
    'room',
    'submitQuiz',
    {
      'code': code,
      'id': id,
      'correct': correct,
      'total': total,
    },
  );

  /// Streams quiz results for the expert as farmers finish.
  _ida.Stream<_i2ffj74j.QuizStats> quizStats(String code) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i2ffj74j.QuizStats>,
        _i2ffj74j.QuizStats
      >(
        'room',
        'quizStats',
        {'code': code},
        {},
      );

  /// Reads a short quiz text aloud in [language], as MP3 bytes.
  _ida.Future<_idt.ByteData> speakText(
    String text,
    String language,
  ) => caller.callServerEndpoint<_idt.ByteData>(
    'room',
    'speakText',
    {
      'text': text,
      'language': language,
    },
  );

  /// Closes the room. Listeners stop receiving lines.
  _ida.Future<void> endRoom(String code) => caller.callServerEndpoint<void>(
    'room',
    'endRoom',
    {'code': code},
  );

  /// Streams captions for a room in [language]. Sends the last 20 lines
  /// first, so someone who joins late can catch up.
  _ida.Stream<_idmj1fml.Caption> listen(
    String code,
    String language,
  ) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_idmj1fml.Caption>,
        _idmj1fml.Caption
      >(
        'room',
        'listen',
        {
          'code': code,
          'language': language,
        },
        {},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final EndpointRoom room = EndpointRoom(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'greeting': greeting,
    'room': room,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}

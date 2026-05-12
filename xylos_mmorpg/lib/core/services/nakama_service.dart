/// NakamaService — Singleton wrapper around Nakama Dart SDK
/// Handles auth, real-time socket, storage, leaderboards, and matchmaking
library;

import 'dart:async';
import 'dart:convert';

import 'package:nakama/nakama.dart';
import 'package:xylos_mmorpg/core/config/nakama_config.dart';

class NakamaService {
  NakamaService._();
  static final NakamaService instance = NakamaService._();

  late NakamaBaseClient _client;
  Session? _session;
  NakamaWebsocketClient? _socket;

  bool get isConnected => _session != null && !_session!.isExpired;

  Session get session {
    if (_session == null) throw StateError('Not authenticated');
    return _session!;
  }

  NakamaWebsocketClient get socket {
    if (_socket == null) throw StateError('Socket not open');
    return _socket!;
  }

  // ── Streams for real-time events ────────────────────────────
  final StreamController<ChannelMessage> _chatController =
      StreamController<ChannelMessage>.broadcast();
  Stream<ChannelMessage> get chatStream => _chatController.stream;

  final StreamController<MatchData> _matchDataController =
      StreamController<MatchData>.broadcast();
  Stream<MatchData> get matchDataStream => _matchDataController.stream;

  final StreamController<MatchPresenceEvent> _presenceController =
      StreamController<MatchPresenceEvent>.broadcast();
  Stream<MatchPresenceEvent> get presenceStream => _presenceController.stream;

  // ── Initialization ───────────────────────────────────────────
  void init() {
    _client = getNakamaClient(
      host: NakamaConfig.host,
      ssl: NakamaConfig.ssl,
      serverKey: NakamaConfig.serverKey,
      httpPort: NakamaConfig.httpPort,
      grpcPort: NakamaConfig.grpcPort,
    );
  }

  // ── Authentication ───────────────────────────────────────────
  Future<Session> authenticateEmail({
    required String email,
    required String password,
    String? username,
    bool create = true,
  }) async {
    _session = await _client.authenticateEmail(
      email: email,
      password: password,
      username: username,
      create: create,
    );
    return _session!;
  }

  Future<Session> authenticateDevice(String deviceId) async {
    _session = await _client.authenticateDevice(deviceId: deviceId);
    return _session!;
  }

  Future<void> refreshSession() async {
    if (_session != null && _session!.isExpired) {
      _session = await _client.sessionRefresh(session: _session!);
    }
  }

  void logout() {
    _socket?.close();
    _socket = null;
    _session = null;
  }

  // ── Socket ───────────────────────────────────────────────────
  Future<void> openSocket() async {
    if (_session == null) throw StateError('Must authenticate first');

    _socket = NakamaWebsocketClient.init(
      host: NakamaConfig.host,
      ssl: NakamaConfig.ssl,
      token: _session!.token,
    );

    _socket!.onChannelMessage.listen((msg) => _chatController.add(msg));
    _socket!.onMatchData.listen((data) => _matchDataController.add(data));
    _socket!.onMatchPresence.listen((evt) => _presenceController.add(evt));
  }

  // ── Chat ─────────────────────────────────────────────────────
  Future<Channel> joinChannel(String channelName) async {
    return await _socket!.joinChannel(
      target: channelName,
      type: ChannelType.room,
      persistence: false,
      hidden: false,
    );
  }

  Future<void> sendChatMessage(String channelId, String content) async {
    await _socket!.sendMessage(
      channelId: channelId,
      content: {'text': content},
    );
  }

  // ── Match / World ────────────────────────────────────────────
  Future<Match> createOrJoinMatch() async {
    // Try to find existing match first
    final matches = await _client.listMatches(
      session: _session!,
      label: NakamaConfig.matchLabel,
      limit: 1,
      minSize: 1,
      maxSize: NakamaConfig.maxMatchPlayers,
    );

    if (matches.matches.isNotEmpty) {
      return await _socket!.joinMatch(matches.matches.first.matchId);
    }
    return await _socket!.createMatch(NakamaConfig.matchLabel);
  }

  Future<void> sendMatchState({
    required String matchId,
    required int opCode,
    required Map<String, dynamic> data,
  }) async {
    final encoded = utf8.encode(jsonEncode(data));
    await _socket!.sendMatchData(
      matchId: matchId,
      opCode: Int64(opCode),
      data: encoded,
    );
  }

  Future<void> leaveMatch(String matchId) async {
    await _socket!.leaveMatch(matchId);
  }

  // ── Storage ──────────────────────────────────────────────────
  Future<void> writeObject({
    required String collection,
    required String key,
    required Map<String, dynamic> value,
    String permissionRead = '1',
    String permissionWrite = '1',
  }) async {
    await _client.writeStorageObjects(
      session: _session!,
      objects: [
        WriteStorageObject(
          collection: collection,
          key: key,
          value: jsonEncode(value),
          permissionRead: StorageReadPermission.ownerRead,
          permissionWrite: StorageWritePermission.ownerWrite,
        ),
      ],
    );
  }

  Future<StorageObject?> readObject({
    required String collection,
    required String key,
    String? userId,
  }) async {
    final result = await _client.readStorageObjects(
      session: _session!,
      objectIds: [
        ReadStorageObjectId(
          collection: collection,
          key: key,
          userId: userId ?? _session!.userId,
        ),
      ],
    );
    return result.objects.isNotEmpty ? result.objects.first : null;
  }

  // ── Leaderboard ──────────────────────────────────────────────
  Future<LeaderboardRecordList> getFactionLeaderboard({int limit = 20}) async {
    return await _client.listLeaderboardRecords(
      session: _session!,
      leaderboardId: NakamaConfig.leaderboardFaction,
      limit: limit,
    );
  }

  Future<void> submitFactionScore(int score) async {
    await _client.writeLeaderboardRecord(
      session: _session!,
      leaderboardId: NakamaConfig.leaderboardFaction,
      score: Int64(score),
    );
  }

  // ── Account ──────────────────────────────────────────────────
  Future<Account> getAccount() async =>
      await _client.getAccount(session: _session!);

  Future<void> updateAccount({String? username, String? displayName}) async {
    await _client.updateAccount(
      session: _session!,
      username: username,
      displayName: displayName,
    );
  }
}

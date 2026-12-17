import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show pi, sin;
import 'dart:ui' show ImageFilter;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_waveform/just_waveform.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_strings.dart';
import '../models/lyrics.dart';
import '../models/playlist.dart';
import '../models/radio_station.dart';
import '../models/smart_rule.dart';
import '../models/track.dart';
import '../models/video_result.dart';
import '../services/backup_service.dart';
import 'collection_detail.dart';
import '../services/global_search.dart';
import '../services/lyrics_service.dart';
import '../services/library_import.dart';
import '../services/library_merge.dart';
import '../services/library_sort.dart';
import '../services/m3u_service.dart';
import '../services/player_service.dart';
import '../services/spotify_service.dart';
import '../services/youtube_account_service.dart';
import '../ui/responsive.dart';
import '../ui/ni_tokens.dart';

part 'library_tab.dart';
part 'home_tab.dart';
part 'queue_tab.dart';
part 'settings_tab.dart';
part 'stream_tab.dart';
part 'lyrics_screen.dart';
part 'now_playing.dart';
part 'radio_view.dart';
part 'waveform.dart';
part 'stats_screens.dart';
part 'app_shell_bits.dart';
part 'global_search.dart';
part 'artist_screen.dart';
part 'station_detail.dart';

String fmt(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

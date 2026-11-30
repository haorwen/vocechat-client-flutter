import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/privacy/email_privacy_provider.dart';
import 'contacts_provider.dart';

enum ContactSearchType { name, email, id }

enum ContactStatus { added, blocked }

enum ContactAction { add, remove, block, unblock }

class ContactPolicy {
  const ContactPolicy({
    this.verificationEnabled = false,
    this.searchEnabled = true,
    this.addEnabled = true,
    this.dmEnabled = true,
    this.invitationsRestricted = true,
  });

  final bool verificationEnabled;
  final bool searchEnabled;
  final bool addEnabled;
  final bool dmEnabled;
  final bool invitationsRestricted;
}

final contactPolicyProvider =
    NotifierProvider<ContactPolicyNotifier, ContactPolicy>(
  ContactPolicyNotifier.new,
);

class ContactPolicyNotifier extends Notifier<ContactPolicy> {
  @override
  ContactPolicy build() {
    ref.watch(emailPrivacyProvider.select((value) => value.session));
    return const ContactPolicy();
  }

  void applyConfig(Map<String, dynamic> data, {required bool initial}) {
    final previous = initial ? const ContactPolicy() : state;
    state = ContactPolicy(
      verificationEnabled: data['contact_verification_enable'] as bool? ??
          previous.verificationEnabled,
      searchEnabled:
          data['search_user_enable'] as bool? ?? previous.searchEnabled,
      addEnabled: data['add_friend_enable'] as bool? ?? previous.addEnabled,
      dmEnabled: data['dm_enable'] as bool? ?? previous.dmEnabled,
      invitationsRestricted: initial || data['ext_settings'] != null
          ? _onlyAdminsCanInvite(data['ext_settings'])
          : previous.invitationsRestricted,
    );
  }
}

bool _onlyAdminsCanInvite(Object? value) {
  if (value is String) {
    try {
      value = jsonDecode(value);
    } on FormatException {
      return false;
    }
  }
  return value is Map && value['admin_only_can_invite'] == true;
}

class ContactRelationship {
  const ContactRelationship(this.user, this.status);

  final ContactInfo user;
  final ContactStatus status;
}

final contactRelationshipsProvider =
    FutureProvider.autoDispose<Map<int, ContactRelationship>>((ref) async {
  final privacy = ref.watch(emailPrivacyProvider);
  if (privacy.accountId == null) return const {};
  final api = ref.watch(contactActionsApiProvider);
  return api.getRelationships(redact: privacy.redact);
});

final contactRemarksProvider =
    NotifierProvider<ContactRemarks, Map<int, String>>(
  ContactRemarks.new,
);

class ContactRemarks extends Notifier<Map<int, String>> {
  @override
  Map<int, String> build() {
    ref.watch(emailPrivacyProvider.select((value) => value.session));
    return const {};
  }

  void reset() => state = const {};

  void apply(int uid, String? remark) {
    final updated = {...state};
    if (remark == null || remark.isEmpty) {
      updated.remove(uid);
    } else {
      updated[uid] = remark;
    }
    state = updated;
  }
}

final contactActionsApiProvider = Provider.autoDispose<ContactActionsApi>(
  (ref) => ContactActionsApi(ref.watch(dioProvider)),
);

class ContactActionsApi {
  const ContactActionsApi(this._dio);

  final Dio _dio;

  Future<Map<int, ContactRelationship>> getRelationships({
    required bool redact,
  }) async {
    final response = await _dio.get<List<dynamic>>('/api/user/contacts');
    final relationships = <int, ContactRelationship>{};
    for (final entry in response.data ?? const []) {
      final data = Map<String, dynamic>.from(entry as Map);
      final status = switch (data['contact_info']?['status']) {
        'added' => ContactStatus.added,
        'blocked' => ContactStatus.blocked,
        _ => null,
      };
      if (status == null) continue;
      final user = ContactInfo.fromJson(
        Map<String, dynamic>.from(data['target_info'] as Map),
      );
      relationships[user.uid] =
          ContactRelationship(redact ? user.withEmail(null) : user, status);
    }
    return relationships;
  }

  Future<ContactInfo?> search(ContactSearchType type, String keyword) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/user/search',
      data: {'search_type': type.name, 'keyword': keyword},
    );
    final data = response.data;
    return data == null ? null : ContactInfo.fromJson(data);
  }

  Future<void> updateStatus(int uid, ContactAction action) async {
    await _dio.post('/api/user/update_contact_status', data: {
      'target_uid': uid,
      'action': action.name,
    });
  }

  Future<void> setRemark(int uid, String remark) async {
    await _dio.put('/api/user/contact_remark', data: {
      'contact_uid': uid,
      'remark': remark,
    });
  }
}

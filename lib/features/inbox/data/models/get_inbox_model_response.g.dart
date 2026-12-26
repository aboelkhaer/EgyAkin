// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_inbox_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetInboxModelResponse _$GetInboxModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetInboxModelResponse(
  value: json['value'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : InboxDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GetInboxModelResponseToJson(
  _GetInboxModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'message': instance.message,
  'data': instance.data,
};

_InboxDataModel _$InboxDataModelFromJson(Map<String, dynamic> json) =>
    _InboxDataModel(
      filter: json['filter'] as String?,
      counts: _inboxCountsFromJson(json['counts']),
      sectionCounts: json['section_counts'] == null
          ? null
          : InboxSectionCountsModel.fromJson(
              json['section_counts'] as Map<String, dynamic>,
            ),
      totalUnread: _flexibleIntFromJson(json['total_unread']),
      filterTitles: (json['filter_titles'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
      sectionTitles: (json['section_titles'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => InboxItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: json['meta'] == null
          ? null
          : InboxPaginatorMetaModel.fromJson(
              json['meta'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$InboxDataModelToJson(_InboxDataModel instance) =>
    <String, dynamic>{
      'filter': instance.filter,
      'counts': _inboxCountsToJson(instance.counts),
      'section_counts': instance.sectionCounts,
      'total_unread': instance.totalUnread,
      'filter_titles': instance.filterTitles,
      'section_titles': instance.sectionTitles,
      'items': instance.items,
      'meta': instance.meta,
    };

_InboxSectionCountsModel _$InboxSectionCountsModelFromJson(
  Map<String, dynamic> json,
) => _InboxSectionCountsModel(
  priority: _flexibleIntFromJson(json['priority']),
  earlier: _flexibleIntFromJson(json['earlier']),
);

Map<String, dynamic> _$InboxSectionCountsModelToJson(
  _InboxSectionCountsModel instance,
) => <String, dynamic>{
  'priority': instance.priority,
  'earlier': instance.earlier,
};

_InboxItemModel _$InboxItemModelFromJson(Map<String, dynamic> json) =>
    _InboxItemModel(
      source: json['source'] as String?,
      id: (json['id'] as num?)?.toInt(),
      chatType: json['chat_type'] as String?,
      contextId: _flexibleIntFromJson(json['context_id']),
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      counterpart: json['counterpart'] == null
          ? null
          : ChatUserModel.fromJson(json['counterpart'] as Map<String, dynamic>),
      image: json['image'] as String?,
      isUrgent: _flexibleBoolFromJson(json['is_urgent']),
      unreadCount: _flexibleIntFromJson(json['unread_count']),
      section: json['section'] as String?,
      lastMessage: json['last_message'] == null
          ? null
          : InboxLastMessageModel.fromJson(
              json['last_message'] as Map<String, dynamic>,
            ),
      isOpen: _flexibleBoolFromJson(json['is_open']),
      direction: json['direction'] as String?,
      lastActivityAt: json['last_activity_at'] as String?,
      isPinned: _flexibleBoolFromJson(json['is_pinned']),
      isMuted: _flexibleBoolFromJson(json['is_muted']),
    );

Map<String, dynamic> _$InboxItemModelToJson(_InboxItemModel instance) =>
    <String, dynamic>{
      'source': instance.source,
      'id': instance.id,
      'chat_type': instance.chatType,
      'context_id': instance.contextId,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'counterpart': instance.counterpart,
      'image': instance.image,
      'is_urgent': instance.isUrgent,
      'unread_count': instance.unreadCount,
      'section': instance.section,
      'last_message': instance.lastMessage,
      'is_open': instance.isOpen,
      'direction': instance.direction,
      'last_activity_at': instance.lastActivityAt,
      'is_pinned': instance.isPinned,
      'is_muted': instance.isMuted,
    };

_InboxLastMessageModel _$InboxLastMessageModelFromJson(
  Map<String, dynamic> json,
) => _InboxLastMessageModel(
  id: (json['id'] as num?)?.toInt(),
  type: json['type'] as String?,
  content: json['content'] as String?,
  senderId: _flexibleIntFromJson(json['sender_id']),
  isMine: _flexibleBoolFromJson(json['is_mine']),
  status: json['status'] as String?,
  createdAt: json['created_at'] as String?,
  attachments: (json['attachments'] as List<dynamic>?)
      ?.map((e) => ChatAttachmentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$InboxLastMessageModelToJson(
  _InboxLastMessageModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'content': instance.content,
  'sender_id': instance.senderId,
  'is_mine': instance.isMine,
  'status': instance.status,
  'created_at': instance.createdAt,
  'attachments': instance.attachments,
};

_InboxPaginatorMetaModel _$InboxPaginatorMetaModelFromJson(
  Map<String, dynamic> json,
) => _InboxPaginatorMetaModel(
  currentPage: _flexibleIntFromJson(json['current_page']),
  perPage: _flexibleIntFromJson(json['per_page']),
  total: _flexibleIntFromJson(json['total']),
  lastPage: _flexibleIntFromJson(json['last_page']),
);

Map<String, dynamic> _$InboxPaginatorMetaModelToJson(
  _InboxPaginatorMetaModel instance,
) => <String, dynamic>{
  'current_page': instance.currentPage,
  'per_page': instance.perPage,
  'total': instance.total,
  'last_page': instance.lastPage,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_api_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatEnvelopeModel _$ChatEnvelopeModelFromJson(Map<String, dynamic> json) =>
    _ChatEnvelopeModel(
      value: json['value'] as bool?,
      message: json['message'] as String?,
      data: json['data'],
    );

Map<String, dynamic> _$ChatEnvelopeModelToJson(_ChatEnvelopeModel instance) =>
    <String, dynamic>{
      'value': instance.value,
      'message': instance.message,
      'data': instance.data,
    };

_ChatUserModel _$ChatUserModelFromJson(Map<String, dynamic> json) =>
    _ChatUserModel(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      lname: json['lname'] as String?,
      image: json['image'] as String?,
      specialty: json['specialty'] as String?,
      workingplace: json['workingplace'] as String?,
      isSyndicateCardRequired: json['isSyndicateCardRequired'] as String?,
      role: json['role'] as String?,
      joinedAt: json['joined_at'] as String?,
      muteNotifications: _flexibleBoolFromJson(json['mute_notifications']),
    );

Map<String, dynamic> _$ChatUserModelToJson(_ChatUserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'lname': instance.lname,
      'image': instance.image,
      'specialty': instance.specialty,
      'workingplace': instance.workingplace,
      'isSyndicateCardRequired': instance.isSyndicateCardRequired,
      'role': instance.role,
      'joined_at': instance.joinedAt,
      'mute_notifications': instance.muteNotifications,
    };

_ChatAttachmentModel _$ChatAttachmentModelFromJson(Map<String, dynamic> json) =>
    _ChatAttachmentModel(
      id: (json['id'] as num?)?.toInt(),
      type: json['type'] as String?,
      originalName: json['original_name'] as String?,
      mimeType: json['mime_type'] as String?,
      sizeBytes: _flexibleIntFromJson(json['size_bytes']),
      durationSeconds: _flexibleIntFromJson(json['duration_seconds']),
      url: _attachmentUrlFromJson(json['url']),
    );

Map<String, dynamic> _$ChatAttachmentModelToJson(
  _ChatAttachmentModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'original_name': instance.originalName,
  'mime_type': instance.mimeType,
  'size_bytes': instance.sizeBytes,
  'duration_seconds': instance.durationSeconds,
  'url': instance.url,
};

_ChatReactionModel _$ChatReactionModelFromJson(Map<String, dynamic> json) =>
    _ChatReactionModel(
      emoji: json['emoji'] as String?,
      count: _flexibleIntFromJson(json['count']),
      users: (json['users'] as List<dynamic>?)
          ?.map((e) => ChatUserModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ChatReactionModelToJson(_ChatReactionModel instance) =>
    <String, dynamic>{
      'emoji': instance.emoji,
      'count': instance.count,
      'users': instance.users,
    };

_ChatReplyToModel _$ChatReplyToModelFromJson(Map<String, dynamic> json) =>
    _ChatReplyToModel(
      id: (json['id'] as num?)?.toInt(),
      type: json['type'] as String?,
      content: json['content'] as String?,
      senderId: _flexibleIntFromJson(json['sender_id']),
      sender: json['sender'] == null
          ? null
          : ChatUserModel.fromJson(json['sender'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatReplyToModelToJson(_ChatReplyToModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'content': instance.content,
      'sender_id': instance.senderId,
      'sender': instance.sender,
    };

_ChatDeliveryReceiptModel _$ChatDeliveryReceiptModelFromJson(
  Map<String, dynamic> json,
) => _ChatDeliveryReceiptModel(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  lname: json['lname'] as String?,
  image: json['image'] as String?,
  specialty: json['specialty'] as String?,
  workingplace: json['workingplace'] as String?,
  isSyndicateCardRequired: json['isSyndicateCardRequired'] as String?,
  deliveredAt: json['delivered_at'] as String?,
  readAt: json['read_at'] as String?,
);

Map<String, dynamic> _$ChatDeliveryReceiptModelToJson(
  _ChatDeliveryReceiptModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'lname': instance.lname,
  'image': instance.image,
  'specialty': instance.specialty,
  'workingplace': instance.workingplace,
  'isSyndicateCardRequired': instance.isSyndicateCardRequired,
  'delivered_at': instance.deliveredAt,
  'read_at': instance.readAt,
};

_ChatMessageModel _$ChatMessageModelFromJson(Map<String, dynamic> json) =>
    _ChatMessageModel(
      id: (json['id'] as num?)?.toInt(),
      conversationId: _flexibleIntFromJson(json['conversation_id']),
      sender: json['sender'] == null
          ? null
          : ChatUserModel.fromJson(json['sender'] as Map<String, dynamic>),
      type: json['type'] as String?,
      systemEvent: json['system_event'] as String?,
      content: json['content'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => ChatAttachmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      replyTo: json['reply_to'] == null
          ? null
          : ChatReplyToModel.fromJson(json['reply_to'] as Map<String, dynamic>),
      reads: (json['reads'] as List<dynamic>?)
          ?.map((e) => ChatUserModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      readsCount: _flexibleIntFromJson(json['reads_count']),
      reactions: (json['reactions'] as List<dynamic>?)
          ?.map((e) => ChatReactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: json['status'] as String?,
      deliveredToCount: _flexibleIntFromJson(json['delivered_to_count']),
      seenByCount: _flexibleIntFromJson(json['seen_by_count']),
      delivery: (json['delivery'] as List<dynamic>?)
          ?.map(
            (e) => ChatDeliveryReceiptModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      isDeleted: _flexibleBoolFromJson(json['is_deleted']),
      isEdited: _flexibleBoolFromJson(json['is_edited']),
      isForwarded: _flexibleBoolFromJson(json['is_forwarded']),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      mentions: Mention.listFromJson(json['mentions']),
      senderBlocked: _flexibleBoolFromJson(json['sender_blocked']),
    );

Map<String, dynamic> _$ChatMessageModelToJson(_ChatMessageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversation_id': instance.conversationId,
      'sender': instance.sender,
      'type': instance.type,
      'system_event': instance.systemEvent,
      'content': instance.content,
      'attachments': instance.attachments,
      'reply_to': instance.replyTo,
      'reads': instance.reads,
      'reads_count': instance.readsCount,
      'reactions': instance.reactions,
      'status': instance.status,
      'delivered_to_count': instance.deliveredToCount,
      'seen_by_count': instance.seenByCount,
      'delivery': instance.delivery,
      'is_deleted': instance.isDeleted,
      'is_edited': instance.isEdited,
      'is_forwarded': instance.isForwarded,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'mentions': Mention.listToJson(instance.mentions),
      'sender_blocked': instance.senderBlocked,
    };

_ChatMessagesListModelResponse _$ChatMessagesListModelResponseFromJson(
  Map<String, dynamic> json,
) => _ChatMessagesListModelResponse(
  value: json['value'] as bool?,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  hasMore: _flexibleBoolFromJson(json['has_more']),
  conversationId: _flexibleIntFromJson(json['conversation_id']),
);

Map<String, dynamic> _$ChatMessagesListModelResponseToJson(
  _ChatMessagesListModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'message': instance.message,
  'data': instance.data,
  'has_more': instance.hasMore,
  'conversation_id': instance.conversationId,
};

_ChatMessageEnvelopeModelResponse _$ChatMessageEnvelopeModelResponseFromJson(
  Map<String, dynamic> json,
) => _ChatMessageEnvelopeModelResponse(
  value: json['value'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : ChatMessageModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ChatMessageEnvelopeModelResponseToJson(
  _ChatMessageEnvelopeModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'message': instance.message,
  'data': instance.data,
};

_ChatReactionsEnvelopeModelResponse
_$ChatReactionsEnvelopeModelResponseFromJson(Map<String, dynamic> json) =>
    _ChatReactionsEnvelopeModelResponse(
      value: json['value'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ChatReactionsDataModel.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ChatReactionsEnvelopeModelResponseToJson(
  _ChatReactionsEnvelopeModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'message': instance.message,
  'data': instance.data,
};

_ChatReactionsDataModel _$ChatReactionsDataModelFromJson(
  Map<String, dynamic> json,
) => _ChatReactionsDataModel(
  reactions: (json['reactions'] as List<dynamic>?)
      ?.map((e) => ChatReactionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ChatReactionsDataModelToJson(
  _ChatReactionsDataModel instance,
) => <String, dynamic>{'reactions': instance.reactions};

_ChatUsersSearchModelResponse _$ChatUsersSearchModelResponseFromJson(
  Map<String, dynamic> json,
) => _ChatUsersSearchModelResponse(
  value: json['value'] as bool?,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => ChatUserModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ChatUsersSearchModelResponseToJson(
  _ChatUsersSearchModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'message': instance.message,
  'data': instance.data,
};

_ChatPaginatorMeta _$ChatPaginatorMetaFromJson(Map<String, dynamic> json) =>
    _ChatPaginatorMeta(
      currentPage: _flexibleIntFromJson(json['current_page']),
      perPage: _flexibleIntFromJson(json['per_page']),
      total: _flexibleIntFromJson(json['total']),
      lastPage: _flexibleIntFromJson(json['last_page']),
    );

Map<String, dynamic> _$ChatPaginatorMetaToJson(_ChatPaginatorMeta instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'per_page': instance.perPage,
      'total': instance.total,
      'last_page': instance.lastPage,
    };

_ChatMessageSearchHit _$ChatMessageSearchHitFromJson(
  Map<String, dynamic> json,
) => _ChatMessageSearchHit(
  messageId: _flexibleIntFromJson(json['message_id']),
  conversationId: _flexibleIntFromJson(json['conversation_id']),
  chatType: json['chat_type'] as String?,
  contextId: _flexibleIntFromJson(json['context_id']),
  conversationTitle: json['conversation_title'] as String?,
  sender: json['sender'] == null
      ? null
      : ChatUserModel.fromJson(json['sender'] as Map<String, dynamic>),
  content: json['content'] as String?,
  createdAt: json['created_at'] as String?,
  fileNames: (json['file_names'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$ChatMessageSearchHitToJson(
  _ChatMessageSearchHit instance,
) => <String, dynamic>{
  'message_id': instance.messageId,
  'conversation_id': instance.conversationId,
  'chat_type': instance.chatType,
  'context_id': instance.contextId,
  'conversation_title': instance.conversationTitle,
  'sender': instance.sender,
  'content': instance.content,
  'created_at': instance.createdAt,
  'file_names': instance.fileNames,
};

_ChatConversationModel _$ChatConversationModelFromJson(
  Map<String, dynamic> json,
) => _ChatConversationModel(
  id: (json['id'] as num?)?.toInt(),
  type: json['type'] as String?,
  contextId: _flexibleIntFromJson(json['context_id']),
  name: json['name'] as String?,
  description: json['description'] as String?,
  image: json['image'] as String?,
  createdBy: _flexibleIntFromJson(json['created_by']),
  creator: json['creator'] == null
      ? null
      : ChatUserModel.fromJson(json['creator'] as Map<String, dynamic>),
  myRole: json['my_role'] as String?,
  participants: (json['participants'] as List<dynamic>?)
      ?.map((e) => ChatUserModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$ChatConversationModelToJson(
  _ChatConversationModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'context_id': instance.contextId,
  'name': instance.name,
  'description': instance.description,
  'image': instance.image,
  'created_by': instance.createdBy,
  'creator': instance.creator,
  'my_role': instance.myRole,
  'participants': instance.participants,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

_ChatConversationEnvelopeModelResponse
_$ChatConversationEnvelopeModelResponseFromJson(Map<String, dynamic> json) =>
    _ChatConversationEnvelopeModelResponse(
      value: json['value'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ChatConversationModel.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ChatConversationEnvelopeModelResponseToJson(
  _ChatConversationEnvelopeModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'message': instance.message,
  'data': instance.data,
};

_AblyTokenRequestModel _$AblyTokenRequestModelFromJson(
  Map<String, dynamic> json,
) => _AblyTokenRequestModel(
  keyName: json['keyName'] as String?,
  ttl: _flexibleIntFromJson(json['ttl']),
  capability: json['capability'] as String?,
  clientId: json['clientId'] as String?,
  timestamp: _flexibleIntFromJson(json['timestamp']),
  nonce: json['nonce'] as String?,
  mac: json['mac'] as String?,
);

Map<String, dynamic> _$AblyTokenRequestModelToJson(
  _AblyTokenRequestModel instance,
) => <String, dynamic>{
  'keyName': instance.keyName,
  'ttl': instance.ttl,
  'capability': instance.capability,
  'clientId': instance.clientId,
  'timestamp': instance.timestamp,
  'nonce': instance.nonce,
  'mac': instance.mac,
};

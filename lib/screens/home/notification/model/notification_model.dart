import 'package:aura_real/apis/model/user_model.dart';

class NotificationModel {
  String? id;
  UserId? userId;
  String? title;
  String? body;
  NotificationData? data;
  int? type;
  bool? isDeleted;
  String? createdAt;
  String? created_at; // both formats
  String? updatedAt;
  int? v;
  String? timeAgo;

  NotificationModel({
    this.id,
    this.userId,
    this.title,
    this.body,
    this.data,
    this.type,
    this.isDeleted,
    this.createdAt,
    this.created_at,
    this.updatedAt,
    this.v,
    this.timeAgo,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    userId = json['user_id'] != null ? UserId.fromJson(json['user_id']) : null;
    title = json['title'];
    body = json['body'];
    data =
        json['data'] != null ? NotificationData.fromJson(json['data']) : null;
    type = json['type'];
    isDeleted = json['is_deleted'];
    created_at = json['created_at'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    v = json['__v'];
    timeAgo = json['time_ago'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['_id'] = id;
    if (userId != null) {
      map['user_id'] = userId!.toJson();
    }
    map['title'] = title;
    map['body'] = body;
    if (data != null) {
      map['data'] = data!.toJson();
    }
    map['type'] = type;
    map['is_deleted'] = isDeleted;
    map['created_at'] = created_at;
    map['createdAt'] = createdAt;
    map['updatedAt'] = updatedAt;
    map['__v'] = v;
    map['time_ago'] = timeAgo;
    return map;
  }
}

class NotificationData {
  String? userId;
  String? raterId;
  String? rating;
  String? postId;
  String? commentId;
  String? parentCommentId;
  String? commenterId;
  String? followUserId;

  NotificationData({
    this.userId,
    this.raterId,
    this.rating,
    this.postId,
    this.commentId,
    this.parentCommentId,
    this.commenterId,
    this.followUserId,
  });

  NotificationData.fromJson(Map<String, dynamic> json) {
    userId = json['userId']?.toString();
    raterId = json['raterId']?.toString();
    rating = json['rating']?.toString(); // ✅ ensures both int & string work
    postId = json['postId']?.toString() ?? json['post_id']?.toString();
    commentId = json['comment_id']?.toString();
    parentCommentId = json['parent_comment_id']?.toString();
    commenterId = json['commenterId']?.toString();
    followUserId = json['followUserId']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['userId'] = userId;
    map['raterId'] = raterId;
    map['rating'] = rating;
    map['postId'] = postId;
    map['comment_id'] = commentId;
    map['parent_comment_id'] = parentCommentId;
    map['commenterId'] = commenterId;
    map['followUserId'] = followUserId;
    return map;
  }
}

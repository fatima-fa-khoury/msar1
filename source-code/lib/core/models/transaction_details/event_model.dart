import '../reception/api_date_parser.dart';


class EventModel {
  final int id;
  final int actorId;
  final String eventType;
  final String? reason;
  //final String occurredAt;
  final DateTime occurredAt;

  const EventModel({
    required this.id,
    required this.actorId,
    required this.eventType,
    required this.reason,
    required this.occurredAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as int,
      actorId: json['actor_id'] as int,
      eventType: json['event_type'] as String,
      reason: json['reason'] as String?,
     // occurredAt: json['occurred_at'] as String,
     occurredAt: parseRequiredApiDate(
  json['occurred_at'],
  'occurred_at',
),
    );
  }
}

import 'event_model.dart';

class EventPageModel {
  final List<EventModel> events;

  // نحفظ معلومات الترقيم التي يرجعها الخادم
  // دون افتراض أسماء حقول غير موثقة.
  final Map<String, dynamic> pagination;

  const EventPageModel({
    required this.events,
    required this.pagination,
  });

  factory EventPageModel.fromJson(Map<String, dynamic> json) {
    final items = json['data'] as List;

    final paginationData = Map<String, dynamic>.from(json)
      ..remove('data');

    return EventPageModel(
      events: items
          .map(
            (item) => EventModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      pagination: paginationData,
    );
  }
}

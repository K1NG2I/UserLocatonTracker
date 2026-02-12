namespace UserLocationTracker.Api.Dtos;

public record UserActivityLogDto(
    long SourceId,
    string EventType,
    DateTime EventTime,
    double? Latitude,
    double? Longitude,
    string? Label
);

namespace UserLocationTracker.Api.Dtos;

public record RankOutDto(
    long Id,
    string Name,
    int SortOrder,
    DateTime CreatedOn,
    string CreatedBy,
    DateTime UpdatedOn,
    string UpdatedBy
);

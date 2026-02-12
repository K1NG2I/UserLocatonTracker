namespace UserLocationTracker.Api.Dtos;

public record UserUpdateDto(
    string? Username,
    string? Password,
    string? Aadhaar,
    int? RankId,
    bool? IsActive,
    string UpdatedBy
);

namespace UserLocationTracker.Api.Dtos;

public record UserCreateDto(
    string Username,
    string Password,
    string Aadhaar,
    int RankId,
    string CreatedBy
);

public record UserOutDto(
    long Id,
    string Username,
    string AadhaarMasked,
    int RankId,
    bool IsActive,
    DateTime CreatedOn,
    string CreatedBy,
    DateTime UpdatedOn,
    string UpdatedBy
);

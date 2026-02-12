namespace UserLocationTracker.Api.Dtos;

public record LoginLogCreateDto(
    long UserId,
    DateTime LoggedInAt,
    DateTime? LoggedOutAt,
    bool IsLoggedIn,
    string CreatedBy
);

public record LogoutLoginLogDto(
    string UpdatedBy
);

public record LoginLogOutDto(
    long Id,
    long UserId,
    DateTime LoggedInAt,
    DateTime? LoggedOutAt,
    bool IsLoggedIn,
    DateTime CreatedOn,
    string CreatedBy,
    DateTime UpdatedOn,
    string UpdatedBy
);

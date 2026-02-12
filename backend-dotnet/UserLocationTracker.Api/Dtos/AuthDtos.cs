namespace UserLocationTracker.Api.Dtos;

public record LoginRequestDto(string Username, string Password);

public record RegisterRequestDto(
    string Username,
    string Password,
    string Aadhaar,
    int RankId,
    string CreatedBy
);

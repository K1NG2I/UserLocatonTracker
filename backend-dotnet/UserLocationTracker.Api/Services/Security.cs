using System.Security.Cryptography;
using System.Text;

namespace UserLocationTracker.Api.Services;

public static class Security
{
    public static string HashPassword(string password)
    {
        if (string.IsNullOrWhiteSpace(password))
            throw new ArgumentException("Password required", nameof(password));

        var salt = RandomNumberGenerator.GetBytes(16);
        var hash = Rfc2898DeriveBytes.Pbkdf2(
            Encoding.UTF8.GetBytes(password),
            salt,
            100_000,
            HashAlgorithmName.SHA256,
            32
        );

        return $"pbkdf2_sha256$100000${Convert.ToHexString(salt)}${Convert.ToHexString(hash)}";
    }

    public static bool VerifyPassword(string password, string stored)
    {
        try
        {
            var parts = stored.Split('$');
            if (parts.Length != 4 || parts[0] != "pbkdf2_sha256")
                return false;

            var iterations = int.Parse(parts[1]);
            var salt = Convert.FromHexString(parts[2]);
            var expected = Convert.FromHexString(parts[3]);

            var hash = Rfc2898DeriveBytes.Pbkdf2(
                Encoding.UTF8.GetBytes(password),
                salt,
                iterations,
                HashAlgorithmName.SHA256,
                expected.Length
            );

            return CryptographicOperations.FixedTimeEquals(hash, expected);
        }
        catch
        {
            return false;
        }
    }

    public static string MaskAadhaar(string aadhaar)
    {
        var digits = new string(aadhaar.Where(char.IsDigit).ToArray());
        if (digits.Length != 12)
            throw new ArgumentException("Aadhaar must have 12 digits", nameof(aadhaar));
        return $"XXXX-XXXX-{digits[^4..]}";
    }

    public static string HashAadhaar(string aadhaar)
    {
        var digits = new string(aadhaar.Where(char.IsDigit).ToArray());
        if (digits.Length != 12)
            throw new ArgumentException("Aadhaar must have 12 digits", nameof(aadhaar));
        using var sha = SHA256.Create();
        var hash = sha.ComputeHash(Encoding.UTF8.GetBytes(digits));
        return Convert.ToHexString(hash).ToLowerInvariant();
    }
}

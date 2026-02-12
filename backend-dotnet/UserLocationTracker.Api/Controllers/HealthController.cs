using Microsoft.AspNetCore.Mvc;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("health")]
public class HealthController : ControllerBase
{
    [HttpGet]
    public ActionResult<object> GetHealth()
    {
        return Ok(new { status = "ok", time = DateTime.UtcNow });
    }
}

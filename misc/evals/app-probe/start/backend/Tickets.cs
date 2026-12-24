using System.ComponentModel.DataAnnotations;

namespace CallCenter;

public enum TicketStatus { Open, InProgress, Resolved }

public enum TicketPriority { Low, Normal, High }

public record CustomerLink(int Id, string Name);

public record Ticket(
    int Id,
    string Subject,
    string Description,
    TicketStatus Status,
    TicketPriority Priority,
    CustomerLink Customer,
    DateTimeOffset OpenedAt
);

public record OpenTicket(
    int CustomerId,
    [property: Required, StringLength(80)] string Subject,
    [property: Required, StringLength(1000)] string Description,
    TicketPriority Priority
);

public static class Tickets
{
    public static void MapTickets(this IEndpointRouteBuilder app)
    {
        var tickets = app.MapGroup("tickets").WithTags("Tickets");

        tickets.MapGet("", (Store store, TicketStatus? status) =>
            store.Tickets
                .Where(t => status is null || t.Status == status)
                .NewestFirst()
        ).WithName("ListTickets");

        tickets.MapGet("{id}", Results<Ok<Ticket>, NotFound> (Store store, int id) =>
            store.Tickets.Find(t => t.Id == id) is { } ticket
                ? TypedResults.Ok(ticket)
                : TypedResults.NotFound()
        ).WithName("GetTicket");

        tickets.MapPost("", Results<Created<Ticket>, ValidationProblem> (Store store, OpenTicket request) =>
        {
            if (!store.Customers.Exists(c => c.Id == request.CustomerId))
            {
                return TypedResults.ValidationProblem(new Dictionary<string, string[]>
                {
                    [nameof(request.CustomerId)] = ["There is no such customer."]
                });
            }

            var ticket = store.AddTicket(request);

            return TypedResults.Created($"/tickets/{ticket.Id}", ticket);
        }).WithName("OpenTicket");
    }

    public static IEnumerable<Ticket> NewestFirst(this IEnumerable<Ticket> tickets) =>
        tickets.OrderByDescending(t => t.OpenedAt);
}

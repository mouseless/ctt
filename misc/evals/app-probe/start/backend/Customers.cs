namespace CallCenter;

public record Customer(int Id, string Name, string Company, string Email, string Phone, DateOnly CustomerSince);

public static class Customers
{
    public static void MapCustomers(this IEndpointRouteBuilder app)
    {
        var customers = app.MapGroup("customers").WithTags("Customers");

        customers.MapGet("", (Store store, string? search) =>
            store.Customers
                .Where(c => string.IsNullOrWhiteSpace(search) || c.Matches(search))
                .OrderBy(c => c.Name)
        ).WithName("ListCustomers");

        customers.MapGet("{id}", Results<Ok<Customer>, NotFound> (Store store, int id) =>
            store.Customers.Find(c => c.Id == id) is { } customer
                ? TypedResults.Ok(customer)
                : TypedResults.NotFound()
        ).WithName("GetCustomer");

        customers.MapGet("{id}/tickets", Results<Ok<IEnumerable<Ticket>>, NotFound> (Store store, int id) =>
            store.Customers.Exists(c => c.Id == id)
                ? TypedResults.Ok(store.Tickets.Where(t => t.Customer.Id == id).NewestFirst())
                : TypedResults.NotFound()
        ).WithName("ListCustomerTickets");
    }

    static bool Matches(this Customer customer, string search) =>
        customer.Name.Contains(search, StringComparison.OrdinalIgnoreCase) ||
        customer.Company.Contains(search, StringComparison.OrdinalIgnoreCase);
}

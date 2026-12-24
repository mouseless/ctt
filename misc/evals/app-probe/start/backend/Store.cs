using static CallCenter.TicketPriority;
using static CallCenter.TicketStatus;

namespace CallCenter;

/// <summary>Keeps everything in memory, filled with the same sample data at each start.</summary>
public class Store
{
    readonly TimeProvider _time;

    public List<Customer> Customers { get; } =
    [
        new(1, "Ada Brooks", "Northwind Foods", "ada.brooks@northwind.example", "+1 555 0101", new(2021, 3, 14)),
        new(2, "Bora Aydin", "Marmara Lojistik", "bora.aydin@marmara.example", "+90 555 0102", new(2022, 7, 1)),
        new(3, "Chloe Martin", "Atelier Martin", "chloe@ateliermartin.example", "+33 555 0103", new(2020, 11, 23)),
        new(4, "Daniel Weber", "Weber Maschinenbau", "d.weber@weber.example", "+49 555 0104", new(2019, 5, 6)),
        new(5, "Elif Kaya", "Kaya Optik", "elif@kayaoptik.example", "+90 555 0105", new(2023, 1, 30)),
        new(6, "Femi Okafor", "Lagos Solar", "femi.okafor@lagossolar.example", "+234 555 0106", new(2024, 9, 12)),
        new(7, "Grace Lin", "Harbor Clinic", "grace.lin@harborclinic.example", "+1 555 0107", new(2022, 2, 18)),
        new(8, "Hugo Silva", "Silva Turismo", "hugo@silvaturismo.example", "+351 555 0108", new(2025, 4, 3))
    ];
    public List<Ticket> Tickets { get; } = [];

    public Store(TimeProvider time)
    {
        _time = time;

        AddTicket(new(4, "Machine manual is missing", "The manual for the new press wasn't in the box.", Low), Resolved, hoursAgo: 340);
        AddTicket(new(1, "Invoice shows the wrong address", "The March invoice still has our old address.", Normal), Resolved, hoursAgo: 196);
        AddTicket(new(3, "Can't change the delivery date", "The date field is grey on order 4417.", Normal), InProgress, hoursAgo: 75);
        AddTicket(new(7, "Appointment reminders stopped", "Patients haven't received reminders since Monday.", High), InProgress, hoursAgo: 52);
        AddTicket(new(2, "Shipment stuck at customs", "Shipment 88213 hasn't moved for three days.", High), hoursAgo: 30);
        AddTicket(new(1, "Add a second user", "Our new accountant needs access.", Low), hoursAgo: 26);
        AddTicket(new(5, "Lenses arrived scratched", "Four of the twelve lenses are scratched.", Normal), hoursAgo: 9);
        AddTicket(new(6, "Panel output reads zero", "The dashboard shows no output, but the panels work.", High), hoursAgo: 3);
        AddTicket(new(1, "Payment was taken twice", "The card was charged twice on Friday.", High), hoursAgo: 1);
    }

    public Ticket AddTicket(OpenTicket request, TicketStatus status = Open, int hoursAgo = 0)
    {
        var customer = Customers.Single(c => c.Id == request.CustomerId);
        var ticket = new Ticket(
            Id: Tickets.Count + 1,
            Subject: request.Subject,
            Description: request.Description,
            Status: status,
            Priority: request.Priority,
            Customer: new(customer.Id, customer.Name),
            OpenedAt: _time.GetUtcNow().AddHours(-hoursAgo)
        );
        Tickets.Add(ticket);

        return ticket;
    }
}

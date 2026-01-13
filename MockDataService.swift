import Foundation

/// Provides deterministic local data so the UI can be demonstrated without any backend.
/// All screens share this singleton to stay in sync when appointments are created/cancelled.
final class MockDataService {
    static let shared = MockDataService()

    private let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private var providers: [ProviderResponse] = []
    private var providerDetails: [String: ProviderDetailResponse] = [:]
    private var resources: [ResourceResponse] = []
    private var appointments: [AppointmentResponse] = []

    private let demoUser: UserResponse = .init(
        id: "demo-user",
        name: "Alex Rivera",
        email: "alex@kindred.app",
        phone: "+1 (415) 555-0113",
        profileImage: nil,
        childName: "Liam",
        childAge: 9,
        childDiagnosis: "Autism Spectrum",
        userType: "parent"
    )

    private init() {
        seedProviders()
        seedResources()
        seedAppointments()
    }

    // MARK: - Provider Data

    func getProviders() -> [ProviderResponse] {
        providers
    }

    func getProviderDetails(for providerId: String) -> ProviderDetailResponse? {
        providerDetails[providerId]
    }

    // MARK: - Resources

    func getResources(featuredOnly: Bool = false) -> [ResourceResponse] {
        featuredOnly ? resources.filter { $0.featured } : resources
    }

    func getResourceDetails(for id: String) -> ResourceResponse? {
        resources.first { $0.id == id }
    }

    // MARK: - Appointments

    func getAppointments() -> [AppointmentResponse] {
        appointments
    }

    @discardableResult
    func createAppointment(
        providerId: String,
        serviceType: String,
        appointmentDate: Date,
        durationMinutes: Int,
        isRemote: Bool,
        notes: String?
    ) -> CreateAppointmentResponse {
        guard let provider = providers.first(where: { $0.id == providerId }) else {
            return CreateAppointmentResponse(message: "Provider unavailable in demo data", appointmentId: UUID().uuidString)
        }

        let id = UUID().uuidString
        let details = AppointmentResponse.AppointmentDetails(
            id: id,
            providerId: providerId,
            userId: demoUser.id ?? "demo-user",
            serviceType: serviceType,
            appointmentDate: isoFormatter.string(from: appointmentDate),
            durationMinutes: durationMinutes,
            status: "scheduled",
            isRemote: isRemote,
            meetingLink: isRemote ? "https://kindred.app/meet/\(id.prefix(6))" : nil,
            notes: notes,
            createdAt: isoFormatter.string(from: Date())
        )

        let appointment = AppointmentResponse(
            id: id,
            appointment: details,
            provider: .init(
                id: provider.id,
                name: provider.user.name,
                specialties: provider.provider.specialties,
                profileImage: provider.user.profileImage
            ),
            user: .init(
                id: demoUser.id ?? "demo-user",
                name: demoUser.name,
                email: demoUser.email,
                phone: demoUser.phone
            )
        )

        appointments.append(appointment)

        return CreateAppointmentResponse(
            message: "Appointment scheduled with \(provider.user.name)",
            appointmentId: id
        )
    }

    @discardableResult
    func cancelAppointment(id: String) -> CancelAppointmentResponse {
        guard let index = appointments.firstIndex(where: { $0.id == id }) else {
            return CancelAppointmentResponse(message: "Appointment already removed")
        }

        let existing = appointments[index]
        let newDetails = AppointmentResponse.AppointmentDetails(
            id: existing.appointment.id,
            providerId: existing.appointment.providerId,
            userId: existing.appointment.userId,
            serviceType: existing.appointment.serviceType,
            appointmentDate: existing.appointment.appointmentDate,
            durationMinutes: existing.appointment.durationMinutes,
            status: "cancelled",
            isRemote: existing.appointment.isRemote,
            meetingLink: existing.appointment.meetingLink,
            notes: existing.appointment.notes,
            createdAt: existing.appointment.createdAt
        )

        appointments[index] = AppointmentResponse(
            id: existing.id,
            appointment: newDetails,
            provider: existing.provider,
            user: existing.user
        )

        return CancelAppointmentResponse(message: "Appointment cancelled")
    }

    // MARK: - Seed Data

    private func seedProviders() {
        let therapist = ProviderResponse(
            id: "prov-therapist",
            user: .init(
                id: "user-therapist",
                name: "Dr. Maya Patel",
                email: "maya@kindred.app",
                phone: "+1 (917) 555-0192",
                profileImage: nil,
                childName: nil,
                childAge: nil,
                childDiagnosis: nil,
                userType: "provider"
            ),
            provider: .init(
                id: "prov-therapist-details",
                specialties: ["Occupational Therapy", "Sensory Integration"],
                qualifications: ["OTD, Columbia University", "ASD Certified"],
                experience: 8,
                rating: 4.8,
                reviewCount: 42,
                services: ["Play-based therapy", "Parent coaching"],
                availability: [
                    .init(dayOfWeek: "Monday", startTime: "09:00", endTime: "14:00"),
                    .init(dayOfWeek: "Thursday", startTime: "11:00", endTime: "16:00")
                ],
                hourlyRate: 120,
                city: "New York",
                verified: true,
                bio: "Helps families build regulation rituals that fit real life."
            )
        )

        let speechCoach = ProviderResponse(
            id: "prov-speech",
            user: .init(
                id: "user-speech",
                name: "Jordan Lee",
                email: "jordan@kindred.app",
                phone: "+1 (312) 555-0149",
                profileImage: nil,
                childName: nil,
                childAge: nil,
                childDiagnosis: nil,
                userType: "provider"
            ),
            provider: .init(
                id: "prov-speech-details",
                specialties: ["Speech Therapy", "AAC"],
                qualifications: ["CCC-SLP", "Early Intervention Specialist"],
                experience: 6,
                rating: 4.6,
                reviewCount: 28,
                services: ["Virtual speech sessions", "Device onboarding"],
                availability: [
                    .init(dayOfWeek: "Tuesday", startTime: "10:00", endTime: "18:00"),
                    .init(dayOfWeek: "Saturday", startTime: "09:30", endTime: "13:30")
                ],
                hourlyRate: 95,
                city: "Chicago",
                verified: true,
                bio: "Turns everyday routines into language moments."
            )
        )

        let behaviorAnalyst = ProviderResponse(
            id: "prov-behavior",
            user: .init(
                id: "user-behavior",
                name: "Sienna Brooks",
                email: "sienna@kindred.app",
                phone: "+1 (206) 555-0183",
                profileImage: nil,
                childName: nil,
                childAge: nil,
                childDiagnosis: nil,
                userType: "provider"
            ),
            provider: .init(
                id: "prov-behavior-details",
                specialties: ["Behavior Therapy", "Family Systems"],
                qualifications: ["BCBA", "Trauma-informed care"],
                experience: 10,
                rating: 4.9,
                reviewCount: 57,
                services: ["Home coaching", "Care team coordination"],
                availability: [
                    .init(dayOfWeek: "Wednesday", startTime: "12:00", endTime: "20:00"),
                    .init(dayOfWeek: "Friday", startTime: "09:00", endTime: "15:00")
                ],
                hourlyRate: 150,
                city: "Seattle",
                verified: true,
                bio: "Co-designs behavior plans that respect the child’s voice."
            )
        )

        providers = [therapist, speechCoach, behaviorAnalyst]

        providerDetails = [
            therapist.id: ProviderDetailResponse(
                provider: therapist,
                reviews: [
                    .init(
                        id: "rev-1",
                        userId: demoUser.id ?? "demo-user",
                        userName: "Alex Rivera",
                        rating: 5,
                        comment: "Maya gave us a sensory routine that actually fits mornings.",
                        createdAt: isoFormatter.string(from: Date().addingTimeInterval(-86_400))
                    )
                ],
                availability: [
                    .init(date: "2025-12-01", startTime: "09:00", endTime: "10:00", isBooked: false),
                    .init(date: "2025-12-03", startTime: "13:00", endTime: "14:00", isBooked: true)
                ]
            ),
            speechCoach.id: ProviderDetailResponse(
                provider: speechCoach,
                reviews: [
                    .init(
                        id: "rev-2",
                        userId: "demo-parent-2",
                        userName: "Priya",
                        rating: 4,
                        comment: "Jordan turned snack time into a language adventure.",
                        createdAt: isoFormatter.string(from: Date().addingTimeInterval(-172_800))
                    )
                ],
                availability: [
                    .init(date: "2025-11-28", startTime: "11:00", endTime: "12:00", isBooked: false)
                ]
            ),
            behaviorAnalyst.id: ProviderDetailResponse(
                provider: behaviorAnalyst,
                reviews: [
                    .init(
                        id: "rev-3",
                        userId: "demo-parent-3",
                        userName: "Marcus",
                        rating: 5,
                        comment: "We finally have a meltdowns plan that feels respectful.",
                        createdAt: isoFormatter.string(from: Date().addingTimeInterval(-259_200))
                    )
                ],
                availability: [
                    .init(date: "2025-12-05", startTime: "15:00", endTime: "16:00", isBooked: false)
                ]
            )
        ]
    }

    private func seedResources() {
        resources = [
            ResourceResponse(
                id: "res-breathing",
                title: "Two-minute Co-regulation Guide",
                description: "Pocket-sized breathing exercises you can do alongside your child.",
                category: "Regulation",
                url: "https://kindred.app/resources/coregulation-guide",
                imageUrl: nil,
                featured: true,
                tags: ["breathing", "routine"],
                createdAt: isoFormatter.string(from: Date().addingTimeInterval(-32_400))
            ),
            ResourceResponse(
                id: "res-sensory",
                title: "Sensory-Friendly Home Checklist",
                description: "Audit your living room in five minutes to reduce overwhelm.",
                category: "Environment",
                url: "https://kindred.app/resources/sensory-checklist",
                imageUrl: nil,
                featured: false,
                tags: ["sensory", "home"],
                createdAt: isoFormatter.string(from: Date().addingTimeInterval(-92_400))
            ),
            ResourceResponse(
                id: "res-school",
                title: "IEP Prep Template",
                description: "Summarize your child’s wins before school meetings.",
                category: "Education",
                url: "https://kindred.app/resources/iep-template",
                imageUrl: nil,
                featured: true,
                tags: ["IEP", "advocacy"],
                createdAt: isoFormatter.string(from: Date().addingTimeInterval(-192_400))
            )
        ]
    }

    private func seedAppointments() {
        guard let provider = providers.first else { return }
        let nextWeek = Date().addingTimeInterval(604_800)
        let lastWeek = Date().addingTimeInterval(-604_800)

        appointments = [
            AppointmentResponse(
                id: "appt-upcoming",
                appointment: .init(
                    id: "appt-upcoming",
                    providerId: provider.id,
                    userId: demoUser.id ?? "demo-user",
                    serviceType: "Parent Coaching",
                    appointmentDate: isoFormatter.string(from: nextWeek),
                    durationMinutes: 60,
                    status: "scheduled",
                    isRemote: true,
                    meetingLink: "https://kindred.app/meet/coaching",
                    notes: "Focus on morning routines",
                    createdAt: isoFormatter.string(from: Date())
                ),
                provider: .init(
                    id: provider.id,
                    name: provider.user.name,
                    specialties: provider.provider.specialties,
                    profileImage: provider.user.profileImage
                ),
                user: .init(
                    id: demoUser.id ?? "demo-user",
                    name: demoUser.name,
                    email: demoUser.email,
                    phone: demoUser.phone
                )
            ),
            AppointmentResponse(
                id: "appt-past",
                appointment: .init(
                    id: "appt-past",
                    providerId: provider.id,
                    userId: demoUser.id ?? "demo-user",
                    serviceType: "Sensory Consult",
                    appointmentDate: isoFormatter.string(from: lastWeek),
                    durationMinutes: 45,
                    status: "completed",
                    isRemote: false,
                    meetingLink: nil,
                    notes: "Reviewed bedtime plan",
                    createdAt: isoFormatter.string(from: lastWeek.addingTimeInterval(-3_600))
                ),
                provider: .init(
                    id: provider.id,
                    name: provider.user.name,
                    specialties: provider.provider.specialties,
                    profileImage: provider.user.profileImage
                ),
                user: .init(
                    id: demoUser.id ?? "demo-user",
                    name: demoUser.name,
                    email: demoUser.email,
                    phone: demoUser.phone
                )
            )
        ]
    }
}


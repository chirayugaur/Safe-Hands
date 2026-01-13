//
//  ProviderDetailView.swift
//  Kindred
//
//  Detailed provider profile with booking functionality
//

import SwiftUI

struct ProviderDetailView: View {
    let provider: MockProvider
    @State private var selectedTimeSlot: String?
    @State private var showBookingSheet = false
    @State private var showSuccessAlert = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Provider Header
                ProviderHeaderSection(provider: provider)
                
                // Quick Stats
                QuickStatsRow(provider: provider)
                    .padding(.horizontal, Theme.spacing)
                
                // About Section
                AboutSection(provider: provider)
                    .padding(.horizontal, Theme.spacing)
                
                // Qualifications
                QualificationsSection(qualifications: provider.qualifications)
                    .padding(.horizontal, Theme.spacing)
                
                // Languages
                LanguagesSection(languages: provider.languages)
                    .padding(.horizontal, Theme.spacing)
                
                // Available Time Slots
                AvailableSlotsSection(
                    slots: provider.availableSlots,
                    selectedSlot: $selectedTimeSlot
                )
                .padding(.horizontal, Theme.spacing)
                
                // Book Appointment Button
                BookAppointmentButton(
                    isEnabled: selectedTimeSlot != nil,
                    action: {
                        showBookingSheet = true
                    }
                )
                .padding(.horizontal, Theme.spacing)
                .padding(.bottom, Theme.spacingLarge)
            }
        }
        .navigationTitle(provider.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showBookingSheet) {
            BookingConfirmationSheet(
                provider: provider,
                selectedSlot: selectedTimeSlot ?? "",
                onConfirm: {
                    showBookingSheet = false
                    showSuccessAlert = true
                }
            )
        }
        .alert("Booking Confirmed!", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your appointment with \(provider.name) has been scheduled successfully. You'll receive a confirmation email shortly.")
        }
    }
}

// MARK: - Provider Header Section
struct ProviderHeaderSection: View {
    let provider: MockProvider
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            InitialsAvatar(
                name: provider.name,
                size: 120,
                backgroundColor: provider.avatarColor
            )
            
            HStack(spacing: 4) {
                Text(provider.name)
                    .font(Theme.title(26))
                    .foregroundColor(Theme.textPrimary)
                
                if provider.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(Theme.accent)
                        .font(.title3)
                }
            }
            
            Text(provider.specialty)
                .font(Theme.headline(18))
                .foregroundColor(Theme.muted)
            
            HStack(spacing: Theme.spacingSmall) {
                Image(systemName: "mappin.circle.fill")
                    .foregroundColor(.red)
                Text(provider.location)
                    .font(Theme.body())
                    .foregroundColor(Theme.muted)
            }
            
            // Rating
            HStack(spacing: 4) {
                ForEach(0..<5) { index in
                    Image(systemName: index < Int(provider.rating) ? "star.fill" : "star")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
                Text(String(format: "%.1f", provider.rating))
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
                Text("(\(provider.reviewCount) reviews)")
                    .font(Theme.body())
                    .foregroundColor(Theme.muted)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.spacingLarge)
        .background(.ultraThinMaterial)
    }
}

// MARK: - Quick Stats Row
struct QuickStatsRow: View {
    let provider: MockProvider
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            StatCard(icon: "briefcase.fill", value: "\(provider.experience) years", label: "Experience")
            StatCard(icon: "person.2.fill", value: "\(provider.reviewCount)", label: "Patients")
            StatCard(icon: "indianrupeesign.circle.fill", value: provider.sessionFee, label: "Session Fee")
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Theme.accent)
            
            Text(value)
                .font(Theme.headline(16))
                .foregroundColor(Theme.textPrimary)
            
            Text(label)
                .font(Theme.caption())
                .foregroundColor(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - About Section
struct AboutSection: View {
    let provider: MockProvider
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("About")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            Text(provider.bio)
                .font(Theme.body())
                .foregroundColor(Theme.textSecondary)
                .lineSpacing(4)
        }
    }
}

// MARK: - Qualifications Section
struct QualificationsSection: View {
    let qualifications: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Qualifications")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            VStack(alignment: .leading, spacing: Theme.spacingSmall) {
                ForEach(qualifications, id: \.self) { qualification in
                    HStack(spacing: Theme.spacingSmall) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(Theme.body())
                        
                        Text(qualification)
                            .font(Theme.body())
                            .foregroundColor(Theme.textPrimary)
                    }
                }
            }
            .padding(Theme.spacing)
            .cardStyle()
        }
    }
}

// MARK: - Languages Section
struct LanguagesSection: View {
    let languages: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Languages")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Theme.spacingSmall) {
                ForEach(languages, id: \.self) { language in
                    Text(language)
                        .font(Theme.caption())
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.accent)
                        .cornerRadius(Theme.pillCorner)
                }
            }
        }
    }
}

// MARK: - Available Slots Section
struct AvailableSlotsSection: View {
    let slots: [String]
    @Binding var selectedSlot: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Available Time Slots")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.spacingSmall) {
                ForEach(slots, id: \.self) { slot in
                    TimeSlotButton(
                        slot: slot,
                        isSelected: selectedSlot == slot,
                        action: {
                            selectedSlot = slot
                        }
                    )
                }
            }
        }
    }
}

struct TimeSlotButton: View {
    let slot: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(slot)
                .font(Theme.body())
                .foregroundColor(isSelected ? .white : Theme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(Theme.spacing)
                .background(isSelected ? Theme.accent : Theme.cardBackground)
                .cornerRadius(Theme.buttonCorner)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.buttonCorner)
                        .stroke(isSelected ? Theme.accent : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

// MARK: - Book Appointment Button
struct BookAppointmentButton: View {
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "calendar.badge.plus")
                Text("Book Appointment")
            }
            .font(Theme.headline())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(Theme.spacing)
            .background(isEnabled ? Theme.accent : Color.gray)
            .cornerRadius(Theme.buttonCorner)
        }
        .disabled(!isEnabled)
    }
}

// MARK: - Booking Confirmation Sheet
struct BookingConfirmationSheet: View {
    let provider: MockProvider
    let selectedSlot: String
    let onConfirm: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var selectedServiceType = "Initial Consultation"
    @State private var isRemote = true
    @State private var notes = ""
    
    let serviceTypes = ["Initial Consultation", "Follow-up Session", "Assessment", "Parent Training"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Provider") {
                    HStack {
                        InitialsAvatar(name: provider.name, size: 50, backgroundColor: provider.avatarColor)
                        VStack(alignment: .leading) {
                            Text(provider.name)
                                .font(Theme.headline())
                            Text(provider.specialty)
                                .font(Theme.caption())
                                .foregroundColor(Theme.muted)
                        }
                    }
                }
                
                Section("Appointment Details") {
                    HStack {
                        Text("Time Slot")
                        Spacer()
                        Text(selectedSlot)
                            .foregroundColor(Theme.muted)
                    }
                    
                    Picker("Service Type", selection: $selectedServiceType) {
                        ForEach(serviceTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    
                    Toggle("Remote Session", isOn: $isRemote)
                    
                    HStack {
                        Text("Fee")
                        Spacer()
                        Text(provider.sessionFee)
                            .foregroundColor(Theme.accent)
                            .fontWeight(.semibold)
                    }
                }
                
                Section("Additional Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Confirm Booking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        onConfirm()
                    }
                }
            }
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        ProviderDetailView(provider: MockStore.shared.providers[0])
    }
}

//
//  MockData.swift
//  Kindred
//
//  Mock data models and sample data for demo/preview purposes
//

import SwiftUI
import Foundation

// MARK: - Mock Models

struct MockProvider: Identifiable {
    let id: String
    let name: String
    let specialty: String
    let rating: Double
    let reviewCount: Int
    let location: String
    let bio: String
    let isVerified: Bool
    let avatarColor: Color
    let experience: Int
    let qualifications: [String]
    let languages: [String]
    let availableSlots: [String]
    let sessionFee: String
}

struct MockResource: Identifiable {
    let id: String
    let title: String
    let category: String
    let description: String
    let iconName: String
    let backgroundColor: Color
    let content: String
    let readTime: String
    let author: String
}

struct MockAppointment: Identifiable {
    let id: String
    let providerName: String
    let serviceType: String
    let date: Date
    let isRemote: Bool
    let status: String
}

struct MockUser {
    let name: String
    let email: String
    let userType: UserType
    let childInfo: ChildInfo?
}

// MARK: - MockStore Singleton

final class MockStore {
    static let shared = MockStore()
    
    private init() {}
    
    // MARK: - Current User
    let currentUser = MockUser(
        name: "Priya Sharma",
        email: "priya.sharma@example.com",
        userType: .parent,
        childInfo: ChildInfo(
            name: "Aarav",
            age: 6,
            diagnosis: "Autism Spectrum Disorder"
        )
    )
    
    // MARK: - Providers
    let providers: [MockProvider] = [
        MockProvider(
            id: "1",
            name: "Dr. Anjali Mehta",
            specialty: "Speech Therapy",
            rating: 4.8,
            reviewCount: 127,
            location: "Mumbai, Maharashtra",
            bio: "Specialized in pediatric speech therapy with over 12 years of experience working with children on the autism spectrum. I use evidence-based techniques including PROMPT, oral motor therapy, and augmentative communication strategies. My approach is child-centered and family-focused, ensuring that therapy goals align with each family's unique needs and values.",
            isVerified: true,
            avatarColor: .blue,
            experience: 12,
            qualifications: ["M.S. in Speech-Language Pathology", "PROMPT Certified", "ASHA Certified"],
            languages: ["English", "Hindi", "Marathi"],
            availableSlots: ["Mon 10:00 AM", "Mon 2:00 PM", "Wed 11:00 AM", "Fri 3:00 PM"],
            sessionFee: "₹2,500/session"
        ),
        MockProvider(
            id: "2",
            name: "Rajesh Kumar",
            specialty: "Occupational Therapy",
            rating: 4.9,
            reviewCount: 203,
            location: "Bangalore, Karnataka",
            bio: "Expert in sensory integration therapy and daily living skills development for children with special needs. I help children develop fine motor skills, self-care abilities, and sensory processing strategies through play-based interventions.",
            isVerified: true,
            avatarColor: .green,
            experience: 15,
            qualifications: ["M.O.T.", "Sensory Integration Certified", "NDT Trained"],
            languages: ["English", "Hindi", "Kannada"],
            availableSlots: ["Tue 9:00 AM", "Thu 10:00 AM", "Sat 11:00 AM"],
            sessionFee: "₹2,800/session"
        ),
        MockProvider(
            id: "3",
            name: "Dr. Priya Desai",
            specialty: "Behavioral Therapy",
            rating: 4.7,
            reviewCount: 89,
            location: "Delhi, NCR",
            bio: "Board-certified behavior analyst specializing in Applied Behavior Analysis (ABA) for autism. I create individualized treatment plans focusing on communication, social skills, and reducing challenging behaviors.",
            isVerified: true,
            avatarColor: .purple,
            experience: 10,
            qualifications: ["BCBA", "M.A. Psychology", "RBT Supervisor"],
            languages: ["English", "Hindi"],
            availableSlots: ["Mon 3:00 PM", "Wed 4:00 PM", "Fri 2:00 PM"],
            sessionFee: "₹3,000/session"
        ),
        MockProvider(
            id: "4",
            name: "Amit Patel",
            specialty: "Physical Therapy",
            rating: 4.6,
            reviewCount: 156,
            location: "Pune, Maharashtra",
            bio: "Pediatric physical therapist focusing on motor skills development and coordination. I work with children to improve strength, balance, and movement patterns through fun, engaging activities.",
            isVerified: false,
            avatarColor: .orange,
            experience: 8,
            qualifications: ["MPT Pediatrics", "Bobath Trained"],
            languages: ["English", "Hindi", "Marathi"],
            availableSlots: ["Tue 11:00 AM", "Thu 2:00 PM", "Sat 10:00 AM"],
            sessionFee: "₹2,200/session"
        ),
        MockProvider(
            id: "5",
            name: "Dr. Sneha Reddy",
            specialty: "Special Education",
            rating: 4.9,
            reviewCount: 178,
            location: "Hyderabad, Telangana",
            bio: "Special education consultant with expertise in individualized education programs (IEP). I help families navigate the education system and develop effective learning strategies for their children.",
            isVerified: true,
            avatarColor: .pink,
            experience: 14,
            qualifications: ["Ph.D. Special Education", "IEP Specialist", "Autism Consultant"],
            languages: ["English", "Hindi", "Telugu"],
            availableSlots: ["Mon 1:00 PM", "Wed 10:00 AM", "Fri 11:00 AM"],
            sessionFee: "₹2,600/session"
        ),
        MockProvider(
            id: "6",
            name: "Vikram Singh",
            specialty: "Counseling",
            rating: 4.5,
            reviewCount: 92,
            location: "Chennai, Tamil Nadu",
            bio: "Family counselor helping parents navigate the challenges of raising children with autism. I provide emotional support, coping strategies, and guidance for the entire family unit.",
            isVerified: false,
            avatarColor: .indigo,
            experience: 7,
            qualifications: ["M.A. Counseling Psychology", "Family Therapist"],
            languages: ["English", "Hindi", "Tamil"],
            availableSlots: ["Tue 4:00 PM", "Thu 5:00 PM", "Sat 3:00 PM"],
            sessionFee: "₹2,000/session"
        )
    ]
    
    // MARK: - Resources
    let resources: [MockResource] = [
        MockResource(
            id: "1",
            title: "Understanding Autism Spectrum Disorder",
            category: "Education",
            description: "Comprehensive guide for parents new to autism diagnosis",
            iconName: "book.fill",
            backgroundColor: .orange,
            content: """
            # Understanding Autism Spectrum Disorder
            
            Autism Spectrum Disorder (ASD) is a developmental condition that affects how a person communicates, interacts with others, and experiences the world around them.
            
            ## What is Autism?
            
            Autism is called a "spectrum" disorder because it affects people in different ways and to varying degrees. Some individuals may need significant support in their daily lives, while others may need less support and, in some cases, live entirely independently.
            
            ## Common Signs and Symptoms
            
            **Social Communication:**
            - Difficulty with back-and-forth conversation
            - Reduced sharing of interests or emotions
            - Challenges in understanding social cues
            
            **Repetitive Behaviors:**
            - Repetitive movements or speech
            - Strict adherence to routines
            - Highly focused interests
            
            **Sensory Sensitivities:**
            - Over or under-sensitivity to sounds, lights, textures
            - Unusual reactions to sensory input
            
            ## Early Intervention is Key
            
            Research shows that early intervention can significantly improve outcomes for children with autism. If you notice developmental differences in your child, consult with a healthcare professional for evaluation.
            
            ## Support and Resources
            
            Remember, every child with autism is unique. With the right support, understanding, and interventions, children with autism can thrive and reach their full potential.
            """,
            readTime: "8 min read",
            author: "Dr. Anjali Mehta"
        ),
        MockResource(
            id: "2",
            title: "Communication Strategies for Non-Verbal Children",
            category: "Guide",
            description: "Practical techniques to improve communication",
            iconName: "bubble.left.and.bubble.right.fill",
            backgroundColor: .blue,
            content: "Practical strategies including visual supports, AAC devices, sign language, and PECS to help non-verbal children communicate effectively. Learn how to create a communication-rich environment at home.",
            readTime: "6 min read",
            author: "Rajesh Kumar"
        ),
        MockResource(
            id: "3",
            title: "Sensory Integration Activities",
            category: "Activities",
            description: "Fun activities to help with sensory processing",
            iconName: "hand.raised.fill",
            backgroundColor: .green,
            content: "Discover 20+ sensory activities you can do at home including sensory bins, swinging, jumping, and tactile play. Learn how to identify your child's sensory needs and create a sensory diet.",
            readTime: "10 min read",
            author: "Amit Patel"
        ),
        MockResource(
            id: "4",
            title: "Managing Meltdowns: A Parent's Guide",
            category: "Guide",
            description: "Evidence-based strategies for difficult moments",
            iconName: "heart.fill",
            backgroundColor: .red,
            content: "Understanding the difference between tantrums and meltdowns, identifying triggers, prevention strategies, and how to support your child during and after a meltdown with compassion and patience.",
            readTime: "7 min read",
            author: "Dr. Priya Desai"
        ),
        MockResource(
            id: "5",
            title: "Building Social Skills",
            category: "Education",
            description: "Step-by-step approach to developing social connections",
            iconName: "person.3.fill",
            backgroundColor: .purple,
            content: "Learn how to teach social skills through structured play, social stories, video modeling, and peer-mediated interventions. Includes activities for different age groups and skill levels.",
            readTime: "9 min read",
            author: "Dr. Sneha Reddy"
        ),
        MockResource(
            id: "6",
            title: "Nutrition and Autism",
            category: "Health",
            description: "Dietary considerations and meal planning tips",
            iconName: "fork.knife",
            backgroundColor: .pink,
            content: "Addressing food selectivity, nutritional deficiencies, and creating balanced meal plans. Tips for introducing new foods and managing mealtime challenges with evidence-based approaches.",
            readTime: "8 min read",
            author: "Nutritionist Team"
        ),
        MockResource(
            id: "7",
            title: "Sleep Solutions for Children with Autism",
            category: "Health",
            description: "Creating healthy sleep routines and environments",
            iconName: "moon.fill",
            backgroundColor: .indigo,
            content: "Establish bedtime routines, create sleep-friendly environments, address sensory issues affecting sleep, and learn about sleep hygiene strategies specifically for children with autism.",
            readTime: "7 min read",
            author: "Sleep Specialist"
        ),
        MockResource(
            id: "8",
            title: "Educational Rights and IEP Planning",
            category: "Legal",
            description: "Understanding your child's educational rights in India",
            iconName: "doc.text.fill",
            backgroundColor: .teal,
            content: "Navigate the Indian education system, understand your child's rights under the Rights of Persons with Disabilities Act, and learn how to advocate for appropriate educational accommodations and support.",
            readTime: "12 min read",
            author: "Dr. Sneha Reddy"
        )
    ]
    
    // MARK: - Appointments
    let appointments: [MockAppointment] = [
        MockAppointment(
            id: "1",
            providerName: "Dr. Anjali Mehta",
            serviceType: "Speech Therapy Session",
            date: Calendar.current.date(byAdding: .day, value: 1, to: Date())!,
            isRemote: true,
            status: "confirmed"
        ),
        MockAppointment(
            id: "2",
            providerName: "Rajesh Kumar",
            serviceType: "Occupational Therapy Evaluation",
            date: Calendar.current.date(byAdding: .day, value: 3, to: Date())!,
            isRemote: false,
            status: "scheduled"
        ),
        MockAppointment(
            id: "3",
            providerName: "Dr. Priya Desai",
            serviceType: "Behavioral Therapy Session",
            date: Calendar.current.date(byAdding: .day, value: 5, to: Date())!,
            isRemote: true,
            status: "confirmed"
        )
    ]
}

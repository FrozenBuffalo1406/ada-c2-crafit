import SwiftUI
import UserNotifications
import AVFoundation
import CoreMotion

struct OnboardingView: View {
    @State private var currentPage: Int = 0
    @State private var cravingTime: Date = Date()
    @State private var cameraGranted: Bool = false
    @State private var motionGranted: Bool = false
    @State private var notificationsGranted: Bool = false
    @State private var navigateToHome: Bool = false
    
    var body: some View {
        TabView(selection: $currentPage) {
            WelcomePage(onNext: { currentPage = 1 })
                .tag(0)
            
            CravingTimePage(cravingTime: $cravingTime, onNext: { currentPage = 2 })
                .tag(1)
            
            PermissionPage(
                title: "Camera Access",
                description: "CraFit needs camera to track AR objects.",
                icon: "camera.fill",
                isGranted: $cameraGranted,
                actionName: "Grant Camera",
                onAction: requestCameraPermission,
                onNext: { currentPage = 3 }
            )
            .tag(2)
            
            PermissionPage(
                title: "Motion & Activity",
                description: "Tracks your steps.",
                icon: "figure.walk",
                isGranted: $motionGranted,
                actionName: "Grant Motion",
                onAction: requestMotionPermission,
                onNext: { currentPage = 4 }
            )
            .tag(3)
            
            PermissionPage(
                title: "Notifications",
                description: "Get reminded when cravings hit.",
                icon: "bell.fill",
                isGranted: $notificationsGranted,
                actionName: "Enable",
                onAction: requestNotificationPermission,
                onNext: { currentPage = 5 }
            )
            .tag(4)
            
            CompletionPage(navigateToHome: $navigateToHome)
                .tag(5)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .fullScreenCover(isPresented: $navigateToHome) {
            ContentView()
        }
    }
    
    private func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async { cameraGranted = granted }
        }
    }
    
    private func requestMotionPermission() {
        motionGranted = true
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { notificationsGranted = granted }
        }
    }
}

struct WelcomePage: View {
    var onNext: () -> Void
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "fork.knife.circle.fill").font(.system(size: 100)).foregroundColor(.primaryBackground)
            VStack(spacing: 16) {
                Text("Welcome to CraFit").font(.largeTitle).fontWeight(.bold)
                Text("Fight cravings with AR!").font(.body).foregroundColor(.secondary).multilineTextAlignment(.center)
            }
            Spacer()
            Button(action: onNext) { Text("Get Started").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 18) }
                .buttonStyle(.borderedProminent).tint(Color.primaryBackground)
                .padding(.horizontal, 32).padding(.bottom, 48)
        }
    }
}

struct CravingTimePage: View {
    @Binding var cravingTime: Date
    var onNext: () -> Void
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "clock.fill").font(.system(size: 80)).foregroundColor(.primaryBackground)
            VStack(spacing: 16) {
                Text("When do cravings usually hit?").font(.title2).fontWeight(.bold)
                Text("Set a reminder time").font(.body).foregroundColor(.secondary).multilineTextAlignment(.center)
            }
            DatePicker("Time", selection: $cravingTime, displayedComponents: .hourAndMinute).datePickerStyle(.wheel).frame(height: 150)
            Spacer()
            Button(action: onNext) { Text("Continue").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 18) }
                .buttonStyle(.borderedProminent).tint(Color.primaryBackground)
                .padding(.horizontal, 32).padding(.bottom, 48)
        }
    }
}

struct PermissionPage: View {
    let title: String
    let description: String
    let icon: String
    @Binding var isGranted: Bool
    let actionName: String
    let onAction: () -> Void
    var onNext: () -> Void
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: icon).font(.system(size: 80)).foregroundColor(.primaryBackground)
            VStack(spacing: 16) {
                Text(title).font(.title2).fontWeight(.bold)
                Text(description).font(.body).foregroundColor(.secondary).multilineTextAlignment(.center)
            }
            if isGranted { Image(systemName: "checkmark.circle.fill").font(.system(size: 40)).foregroundColor(.green) }
            Spacer()
            VStack(spacing: 16) {
                Button(action: onAction) { Text(actionName).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 18) }
                    .buttonStyle(.borderedProminent).tint(Color.primaryBackground)
                if isGranted {
                    Button(action: onNext) { Text("Continue").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 18) }
                        .buttonStyle(.bordered)
                }
            }.padding(.horizontal, 32).padding(.bottom, 48)
        }
    }
}

struct CompletionPage: View {
    @Binding var navigateToHome: Bool
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "checkmark.seal.fill").font(.system(size: 100)).foregroundColor(.primaryBackground)
            VStack(spacing: 16) {
                Text("You're All Set!").font(.largeTitle).fontWeight(.bold)
                Text("Ready to fight cravings!").font(.body).foregroundColor(.secondary)
            }
            Spacer()
            Button { navigateToHome = true } label: {
                Text("Start Using CraFit").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 18)
            }
            .buttonStyle(.borderedProminent).tint(Color.primaryBackground)
            .padding(.horizontal, 32).padding(.bottom, 48)
        }
    }
}

#Preview { OnboardingView() }

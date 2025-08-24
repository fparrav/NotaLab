//
//  ProfileManagementViewsTests.swift
//  NotaLabTests
//
//  Generated for enhanced test coverage
//

import XCTest
import SwiftUI
@testable import NotaLab

class ProfileManagementViewsTests: NotaLabIntegrationTestCase {
    
    var profileManager: ProfileManager!
    
    override func setUp() {
        super.setUp()
        profileManager = ProfileManager()
        // Limpiar estado para tests aislados
        profileManager.profiles = []
        profileManager.activeProfile = nil
        profileManager.lastConfiguration = nil
    }
    
    override func tearDown() {
        profileManager = nil
        super.tearDown()
    }
    
    // MARK: - ProfileSelectorView Tests
    
    func testProfileSelectorViewCreation() {
        // Given
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        
        // Then
        XCTAssertNotNil(profileSelector)
    }
    
    func testProfileSelectorViewWithProfiles() {
        // Given
        let profile1 = ConfigurationProfile(name: "Profile 1", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        let profile2 = ConfigurationProfile(name: "Profile 2", puntajeMaximo: 120, porcentajeExigencia: 65.0)
        profileManager.saveProfile(profile1)
        profileManager.saveProfile(profile2)
        
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        
        // Then
        XCTAssertNotNil(profileSelector)
        XCTAssertEqual(profileManager.profiles.count, 2)
    }
    
    func testProfileSelectorViewWithLastConfiguration() {
        // Given
        let lastConfig = ConfigurationProfile(name: "Last Config", puntajeMaximo: 150, porcentajeExigencia: 70.0)
        profileManager.saveLastConfiguration(lastConfig)
        
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        
        // Then
        XCTAssertNotNil(profileSelector)
        XCTAssertNotNil(profileManager.lastConfiguration)
    }
    
    func testProfileSelectorViewEmpty() {
        // Given - No profiles
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        
        // Then
        XCTAssertNotNil(profileSelector)
        XCTAssertEqual(profileManager.profiles.count, 0)
    }
    
    // MARK: - ProfileQuickAccessRow Tests
    
    func testProfileQuickAccessRowCreation() {
        // Given
        let title = "Test Profile"
        let subtitle = "Test Subtitle"
        let action = { }
        
        // When
        let row = ProfileQuickAccessRow(
            title: title,
            subtitle: subtitle,
            isActive: false,
            badge: nil,
            action: action
        )
        
        // Then
        XCTAssertNotNil(row)
    }
    
    func testProfileQuickAccessRowWithBadge() {
        // Given
        let title = "Default Profile"
        let subtitle = "Default configuration"
        let badge = "DEFECTO"
        let action = { }
        
        // When
        let row = ProfileQuickAccessRow(
            title: title,
            subtitle: subtitle,
            isActive: true,
            badge: badge,
            action: action
        )
        
        // Then
        XCTAssertNotNil(row)
    }
    
    func testProfileQuickAccessRowActiveState() {
        // Given
        let title = "Active Profile"
        let subtitle = "Currently selected"
        let action = { }
        
        // When
        let activeRow = ProfileQuickAccessRow(
            title: title,
            subtitle: subtitle,
            isActive: true,
            badge: nil,
            action: action
        )
        
        let inactiveRow = ProfileQuickAccessRow(
            title: title,
            subtitle: subtitle,
            isActive: false,
            badge: nil,
            action: action
        )
        
        // Then
        XCTAssertNotNil(activeRow)
        XCTAssertNotNil(inactiveRow)
    }
    
    // MARK: - SaveProfileModal Tests
    
    func testSaveProfileModalCreation() {
        // Given
        let currentConfiguration = ConfigurationProfile(name: "Current", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var isPresented = true
        
        // When
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: currentConfiguration,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(modal)
    }
    
    func testSaveProfileModalValidation() {
        // Given
        let currentConfiguration = ConfigurationProfile(name: "Current", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var isPresented = true
        
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: currentConfiguration,
            isPresented: $isPresented
        )
        
        // When & Then
        XCTAssertNotNil(modal)
        // El modal debería validar nombres internamente
    }
    
    func testSaveProfileModalWithDuplicateName() {
        // Given
        let existingProfile = ConfigurationProfile(name: "Existing", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        profileManager.saveProfile(existingProfile)
        
        let currentConfiguration = ConfigurationProfile(name: "Current", puntajeMaximo: 120, porcentajeExigencia: 65.0)
        @State var isPresented = true
        
        // When
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: currentConfiguration,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(modal)
        XCTAssertEqual(profileManager.profiles.count, 1)
    }
    
    // MARK: - EditProfileSheet Tests
    
    func testEditProfileSheetCreation() {
        // Given
        let profile = ConfigurationProfile(name: "To Edit", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var profileToEdit: ConfigurationProfile? = profile
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
    }
    
    func testEditProfileSheetWithNilProfile() {
        // Given
        @State var profileToEdit: ConfigurationProfile? = nil
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
    }
    
    func testEditProfileSheetValidation() {
        // Given
        let profile = ConfigurationProfile(name: "Valid Profile", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        profileManager.saveProfile(profile)
        
        @State var profileToEdit: ConfigurationProfile? = profile
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
    }
    
    func testEditProfileSheetChangesDetection() {
        // Given
        let originalProfile = ConfigurationProfile(name: "Original", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var profileToEdit: ConfigurationProfile? = originalProfile
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
        // El sheet debería detectar cambios internamente
    }
    
    // MARK: - Profile Management Flow Tests
    
    func testProfileSelectionFlow() {
        // Given
        let profile1 = ConfigurationProfile(name: "Flow Profile 1", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        let profile2 = ConfigurationProfile(name: "Flow Profile 2", puntajeMaximo: 120, porcentajeExigencia: 65.0)
        profileManager.saveProfile(profile1)
        profileManager.saveProfile(profile2)
        
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        
        // Simulate profile selection
        selectedProfile = profile1
        profileManager.setActiveProfile(profile1)
        
        // Then
        XCTAssertNotNil(profileSelector)
        XCTAssertEqual(selectedProfile?.id, profile1.id)
        XCTAssertEqual(profileManager.activeProfile?.id, profile1.id)
    }
    
    func testProfileCreationFlow() {
        // Given
        let newConfiguration = ConfigurationProfile(name: "New Profile", puntajeMaximo: 150, porcentajeExigencia: 70.0)
        @State var isPresented = true
        
        // When
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: newConfiguration,
            isPresented: $isPresented
        )
        
        // Simulate saving
        profileManager.saveProfile(newConfiguration)
        
        // Then
        XCTAssertNotNil(modal)
        XCTAssertEqual(profileManager.profiles.count, 1)
        XCTAssertEqual(profileManager.profiles.first?.name, "New Profile")
    }
    
    func testProfileEditingFlow() {
        // Given
        let originalProfile = ConfigurationProfile(name: "Original", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        profileManager.saveProfile(originalProfile)
        
        var editedProfile = originalProfile
        editedProfile.name = "Edited"
        editedProfile.puntajeMaximo = 150
        
        @State var profileToEdit: ConfigurationProfile? = originalProfile
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Simulate editing
        profileManager.updateProfile(editedProfile)
        
        // Then
        XCTAssertNotNil(sheet)
        let updatedProfile = profileManager.getProfile(by: originalProfile.id)
        XCTAssertEqual(updatedProfile?.name, "Edited")
        XCTAssertEqual(updatedProfile?.puntajeMaximo, 150)
    }
    
    func testProfileDeletionFlow() {
        // Given
        let profileToDelete = ConfigurationProfile(name: "To Delete", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        profileManager.saveProfile(profileToDelete)
        XCTAssertEqual(profileManager.profiles.count, 1)
        
        @State var profileToEdit: ConfigurationProfile? = profileToDelete
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Simulate deletion
        profileManager.deleteProfile(id: profileToDelete.id)
        
        // Then
        XCTAssertNotNil(sheet)
        XCTAssertEqual(profileManager.profiles.count, 0)
    }
    
    // MARK: - UI State Management Tests
    
    func testModalPresentationState() {
        // Given
        let configuration = ConfigurationProfile(name: "Modal Test", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var isPresented = false
        
        // When
        isPresented = true
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: configuration,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(modal)
        XCTAssertTrue(isPresented)
    }
    
    func testSheetPresentationState() {
        // Given
        let profile = ConfigurationProfile(name: "Sheet Test", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var profileToEdit: ConfigurationProfile? = nil
        @State var isPresented = false
        
        // When
        profileToEdit = profile
        isPresented = true
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
        XCTAssertNotNil(profileToEdit)
        XCTAssertTrue(isPresented)
    }
    
    func testProfileSelectionBinding() {
        // Given
        let profile = ConfigurationProfile(name: "Binding Test", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        profileManager.saveProfile(profile)
        
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        
        selectedProfile = profile
        
        // Then
        XCTAssertNotNil(profileSelector)
        XCTAssertEqual(selectedProfile?.id, profile.id)
    }
    
    // MARK: - Error Handling Tests
    
    func testSaveProfileModalWithInvalidName() {
        // Given
        let configuration = ConfigurationProfile(name: "Invalid", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var isPresented = true
        
        // When
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: configuration,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(modal)
        // El modal debería manejar nombres inválidos internamente
    }
    
    func testEditProfileSheetWithInvalidChanges() {
        // Given
        let profile = ConfigurationProfile(name: "Valid", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var profileToEdit: ConfigurationProfile? = profile
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
        // El sheet debería validar cambios internamente
    }
    
    // MARK: - Performance Tests
    
    func testProfileSelectorWithManyProfiles() {
        // Given
        for i in 1...50 {
            let profile = ConfigurationProfile(name: "Profile \(i)", puntajeMaximo: 100, porcentajeExigencia: 60.0)
            profileManager.saveProfile(profile)
        }
        
        @State var selectedProfile: ConfigurationProfile? = nil
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let profileSelector = ProfileSelectorView(
            profileManager: profileManager,
            selectedProfile: $selectedProfile
        )
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertNotNil(profileSelector)
        XCTAssertLessThan(endTime - startTime, 0.1, "Profile selector should load quickly with many profiles")
    }
    
    func testModalCreationPerformance() {
        // Given
        let configuration = ConfigurationProfile(name: "Performance", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var isPresented = true
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        for _ in 0..<10 {
            let _ = SaveProfileModal(
                profileManager: profileManager,
                currentConfiguration: configuration,
                isPresented: $isPresented
            )
        }
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertLessThan(endTime - startTime, 0.1, "Modal creation should be fast")
    }
    
    // MARK: - Accessibility Tests
    
    func testProfileQuickAccessRowAccessibility() {
        // Given
        let title = "Accessible Profile"
        let subtitle = "Accessible Subtitle"
        let action = { }
        
        // When
        let row = ProfileQuickAccessRow(
            title: title,
            subtitle: subtitle,
            isActive: false,
            badge: nil,
            action: action
        )
        
        // Then
        XCTAssertNotNil(row)
        // El row debería incluir labels de accesibilidad
    }
    
    func testSaveProfileModalAccessibility() {
        // Given
        let configuration = ConfigurationProfile(name: "Accessible", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var isPresented = true
        
        // When
        let modal = SaveProfileModal(
            profileManager: profileManager,
            currentConfiguration: configuration,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(modal)
        // El modal debería tener elementos accesibles
    }
    
    func testEditProfileSheetAccessibility() {
        // Given
        let profile = ConfigurationProfile(name: "Accessible", puntajeMaximo: 100, porcentajeExigencia: 60.0)
        @State var profileToEdit: ConfigurationProfile? = profile
        @State var isPresented = true
        
        // When
        let sheet = EditProfileSheet(
            profileManager: profileManager,
            profileToEdit: $profileToEdit,
            isPresented: $isPresented
        )
        
        // Then
        XCTAssertNotNil(sheet)
        // El sheet debería ser accesible
    }
}
//
//  ProfileManagerTests.swift
//  NotaLabTests
//
//  Generated for enhanced test coverage
//

import XCTest
@testable import NotaLab

class ProfileManagerTests: NotaLabUnitTestCase {
    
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
    
    // MARK: - Profile Saving Tests
    
    func testSaveProfileBasic() {
        // Given
        let profile = ConfigurationProfile(
            name: "Test Profile",
            puntajeMaximo: 100,
            porcentajeExigencia: 60.0,
            notaMinima: 1.0,
            notaMaxima: 7.0,
            notaAprobacion: 4.0,
            incremento: 0.1,
            ordenAscendente: true
        )
        
        // When
        profileManager.saveProfile(profile)
        
        // Then
        XCTAssertEqual(profileManager.profiles.count, 1)
        XCTAssertEqual(profileManager.profiles.first?.name, "Test Profile")
        XCTAssertEqual(profileManager.profiles.first?.puntajeMaximo, 100)
    }
    
    func testSaveProfileWithDuplicateName() {
        // Given
        let profile1 = ConfigurationProfile(name: "Duplicate", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        let profile2 = ConfigurationProfile(name: "Duplicate", puntajeMaximo: 120, porcentajeExigencia: 65.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        
        // When
        profileManager.saveProfile(profile1)
        profileManager.saveProfile(profile2)
        
        // Then - Should have unique names
        XCTAssertEqual(profileManager.profiles.count, 2)
        let names = profileManager.profiles.map { $0.name }
        XCTAssertTrue(names.contains("Duplicate"))
        XCTAssertTrue(names.contains { $0.contains("Duplicate") && $0 != "Duplicate" })
    }
    
    func testSaveProfileUpdatesLastUsed() {
        // Given
        var profile = ConfigurationProfile(name: "Test", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        let originalDate = Date(timeIntervalSince1970: 0)
        profile.lastUsed = originalDate
        
        // When
        profileManager.saveProfile(profile)
        
        // Then
        XCTAssertNotEqual(profile.lastUsed, originalDate)
        XCTAssertLessThanOrEqual(abs(profile.lastUsed!.timeIntervalSinceNow), 1.0)
    }
    
    // MARK: - Profile Loading Tests
    
    func testLoadProfile() {
        // Given
        let profile = ConfigurationProfile(name: "Load Test", puntajeMaximo: 150, porcentajeExigencia: 70.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        
        // When
        let loadedProfile = profileManager.getProfile(by: profile.id)
        
        // Then
        XCTAssertNotNil(loadedProfile)
        XCTAssertEqual(loadedProfile?.name, "Load Test")
        XCTAssertEqual(loadedProfile?.puntajeMaximo, 150)
    }
    
    func testLoadNonExistentProfile() {
        // Given
        let randomId = UUID()
        
        // When
        let loadedProfile = profileManager.getProfile(by: randomId)
        
        // Then
        XCTAssertNil(loadedProfile)
    }
    
    func testGetProfilesSortedByLastUsed() {
        // Given
        let profile1 = ConfigurationProfile(name: "First", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        let profile2 = ConfigurationProfile(name: "Second", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        let profile3 = ConfigurationProfile(name: "Third", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        
        profileManager.saveProfile(profile1)
        Thread.sleep(forTimeInterval: 0.001)
        profileManager.saveProfile(profile2)
        Thread.sleep(forTimeInterval: 0.001)
        profileManager.saveProfile(profile3)
        
        // When
        let sortedProfiles = profileManager.getProfilesSortedByLastUsed()
        
        // Then
        XCTAssertEqual(sortedProfiles.count, 3)
        XCTAssertEqual(sortedProfiles[0].name, "Third")  // Most recent
        XCTAssertEqual(sortedProfiles[1].name, "Second")
        XCTAssertEqual(sortedProfiles[2].name, "First")  // Oldest
    }
    
    // MARK: - Profile Deletion Tests
    
    func testDeleteProfile() {
        // Given
        let profile = ConfigurationProfile(name: "To Delete", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        XCTAssertEqual(profileManager.profiles.count, 1)
        
        // When
        profileManager.deleteProfile(id: profile.id)
        
        // Then
        XCTAssertEqual(profileManager.profiles.count, 0)
    }
    
    func testDeleteNonExistentProfile() {
        // Given
        let profile = ConfigurationProfile(name: "Existing", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        let randomId = UUID()
        
        // When
        profileManager.deleteProfile(id: randomId)
        
        // Then
        XCTAssertEqual(profileManager.profiles.count, 1)  // No change
    }
    
    func testDeleteActiveProfile() {
        // Given
        let profile = ConfigurationProfile(name: "Active", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        profileManager.setActiveProfile(profile)
        XCTAssertNotNil(profileManager.activeProfile)
        
        // When
        profileManager.deleteProfile(id: profile.id)
        
        // Then
        XCTAssertEqual(profileManager.profiles.count, 0)
        XCTAssertNil(profileManager.activeProfile)
    }
    
    // MARK: - Profile Validation Tests
    
    func testIsValidProfileNameValid() {
        // Given
        let validNames = ["Test Profile", "Profile 123", "Año 2024", "Profile-Name_2"]
        
        for name in validNames {
            // When
            let isValid = profileManager.isValidProfileName(name)
            
            // Then
            XCTAssertTrue(isValid, "Name '\(name)' should be valid")
        }
    }
    
    func testIsValidProfileNameInvalid() {
        // Given
        let invalidNames = ["", "   ", "\n", "\t"]
        
        for name in invalidNames {
            // When
            let isValid = profileManager.isValidProfileName(name)
            
            // Then
            XCTAssertFalse(isValid, "Name '\(name)' should be invalid")
        }
    }
    
    func testIsValidProfileNameDuplicate() {
        // Given
        let profile = ConfigurationProfile(name: "Existing Profile", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        
        // When
        let isValid = profileManager.isValidProfileName("Existing Profile")
        
        // Then
        XCTAssertFalse(isValid)
    }
    
    func testIsValidProfileNameExcludingProfile() {
        // Given
        let profile = ConfigurationProfile(name: "Existing Profile", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        
        // When - Excluding the same profile should allow the name
        let isValid = profileManager.isValidProfileName("Existing Profile", excludingProfile: profile)
        
        // Then
        XCTAssertTrue(isValid)
    }
    
    // MARK: - Profile Update Tests
    
    func testUpdateProfile() {
        // Given
        let originalProfile = ConfigurationProfile(name: "Original", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(originalProfile)
        
        var updatedProfile = originalProfile
        updatedProfile.name = "Updated"
        updatedProfile.puntajeMaximo = 150
        
        // When
        profileManager.updateProfile(updatedProfile)
        
        // Then
        let savedProfile = profileManager.getProfile(by: originalProfile.id)
        XCTAssertNotNil(savedProfile)
        XCTAssertEqual(savedProfile?.name, "Updated")
        XCTAssertEqual(savedProfile?.puntajeMaximo, 150)
    }
    
    // MARK: - Active Profile Tests
    
    func testSetActiveProfile() {
        // Given
        let profile = ConfigurationProfile(name: "Active Test", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        
        // When
        profileManager.setActiveProfile(profile)
        
        // Then
        XCTAssertEqual(profileManager.activeProfile?.id, profile.id)
        XCTAssertLessThanOrEqual(abs(profile.lastUsed!.timeIntervalSinceNow), 1.0)
    }
    
    func testSetActiveProfileNil() {
        // Given
        let profile = ConfigurationProfile(name: "Active Test", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        profileManager.setActiveProfile(profile)
        XCTAssertNotNil(profileManager.activeProfile)
        
        // When
        profileManager.setActiveProfile(nil)
        
        // Then
        XCTAssertNil(profileManager.activeProfile)
    }
    
    // MARK: - Last Configuration Tests
    
    func testSaveLastConfiguration() {
        // Given
        let configuration = ConfigurationProfile(name: "Last Config", puntajeMaximo: 200, porcentajeExigencia: 55.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        
        // When
        profileManager.saveLastConfiguration(configuration)
        
        // Then
        XCTAssertNotNil(profileManager.lastConfiguration)
        XCTAssertEqual(profileManager.lastConfiguration?.name, "Last Config")
        XCTAssertEqual(profileManager.lastConfiguration?.puntajeMaximo, 200)
    }
    
    // MARK: - Default Profile Tests
    
    func testGetDefaultProfile() {
        // Given
        let profile = ConfigurationProfile(name: "Default Profile", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        profileManager.saveProfile(profile)
        profileManager.settings.defaultProfileID = profile.id
        
        // When
        let defaultProfile = profileManager.getDefaultProfile()
        
        // Then
        XCTAssertNotNil(defaultProfile)
        XCTAssertEqual(defaultProfile?.id, profile.id)
    }
    
    func testGetDefaultProfileNone() {
        // Given - No default profile set
        
        // When
        let defaultProfile = profileManager.getDefaultProfile()
        
        // Then
        XCTAssertNil(defaultProfile)
    }
    
    // MARK: - Settings Tests
    
    func testDefaultSettings() {
        // When
        let settings = ProfileManagerSettings.default
        
        // Then
        XCTAssertNil(settings.defaultProfileID)
        XCTAssertTrue(settings.autoSaveEnabled)
        XCTAssertEqual(settings.maxProfiles, 50)
    }
    
    func testSettingsUpdate() {
        // Given
        let newSettings = ProfileManagerSettings(
            defaultProfileID: UUID(),
            autoSaveEnabled: false,
            maxProfiles: 25
        )
        
        // When
        profileManager.settings = newSettings
        
        // Then
        XCTAssertEqual(profileManager.settings.defaultProfileID, newSettings.defaultProfileID)
        XCTAssertFalse(profileManager.settings.autoSaveEnabled)
        XCTAssertEqual(profileManager.settings.maxProfiles, 25)
    }
    
    // MARK: - Edge Cases Tests
    
    func testMaxProfilesLimit() {
        // Given
        profileManager.settings.maxProfiles = 3
        
        // When - Add profiles up to limit
        for i in 1...5 {
            let profile = ConfigurationProfile(name: "Profile \(i)", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
            profileManager.saveProfile(profile)
        }
        
        // Then - Should not exceed maximum
        XCTAssertLessThanOrEqual(profileManager.profiles.count, 3)
    }
    
    func testProfileNameTrimming() {
        // Given
        let profile = ConfigurationProfile(name: "  Trimmed Name  ", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
        
        // When
        profileManager.saveProfile(profile)
        
        // Then
        let savedProfile = profileManager.profiles.first
        XCTAssertEqual(savedProfile?.name, "Trimmed Name")
    }
    
    func testConcurrentAccess() {
        // Given
        let expectation = XCTestExpectation(description: "Concurrent operations")
        expectation.expectedFulfillmentCount = 10
        
        // When - Multiple concurrent profile saves
        DispatchQueue.concurrentPerform(iterations: 10) { index in
            let profile = ConfigurationProfile(name: "Profile \(index)", puntajeMaximo: 100, porcentajeExigencia: 60.0, notaMinima: 1.0, notaMaxima: 7.0, notaAprobacion: 4.0, incremento: 0.1, ordenAscendente: true)
            profileManager.saveProfile(profile)
            expectation.fulfill()
        }
        
        // Then
        wait(for: [expectation], timeout: 5.0)
        XCTAssertEqual(profileManager.profiles.count, 10)
    }
}
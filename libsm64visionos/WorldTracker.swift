//
//  WorldTracker.swift
//  libsm64visionos
//
//  Created by Max Thomas on 10/29/25.
//

import ARKit
import GameController

class WorldTracker {
    static let shared = WorldTracker()
    
    var worldTracking: WorldTrackingProvider
    
    var planeDetection: PlaneDetectionProvider!
    var planeAnchors: [UUID: PlaneAnchor] = [:]
    var planeLock = NSObject()
    var planesDirty = false
    
    var meshAnchors: [UUID: MeshAnchor] = [:]
    var meshLock = NSObject()
    var meshesDirty = false
    
    var handTracking: HandTrackingProvider!
    var sceneReconstruction: SceneReconstructionProvider!
    var accessoryTracking: AccessoryTrackingProvider!
    
    var arkitLock = NSObject()
    var trackedAccessories: [GCController] = []
    var trackedStylii: [Any] = []
    var arRunning = false
    var arSession: ARKitSession = ARKitSession()
    
    init(arSession: ARKitSession = ARKitSession(), worldTracking: WorldTrackingProvider = WorldTrackingProvider(), handTracking: HandTrackingProvider = HandTrackingProvider(), sceneReconstruction: SceneReconstructionProvider = SceneReconstructionProvider(), planeDetection: PlaneDetectionProvider = PlaneDetectionProvider(alignments: [.horizontal, .vertical])) {
        self.arSession = arSession
        self.worldTracking = worldTracking
        self.handTracking = handTracking
        self.sceneReconstruction = sceneReconstruction
        self.planeDetection = planeDetection
        self.accessoryTracking = nil
        
        Task {
            await monitorARKitSessionEvents()
        }
    }
    
    private func monitorARKitSessionEvents() async {
        for await event in arSession.events {
            switch event {
            case .dataProviderStateChanged(_, let newState, let error):
                if newState == .stopped {
                    if let error {
                        print("An error occurred: \(error)")
                        //state = .arkitSessionError
                    }
                    //await self.initializeAr()
                }
            case .authorizationChanged(let type, let authorizationStatus):
#if XCODE_BETA_26
                if #available(visionOS 26.0, *) {
                    if type == .accessoryTracking {
                        if authorizationStatus == .denied {
                            //state = .accessoryTrackingNotAuthorized
                        } else if authorizationStatus == .allowed {
                            //state = .startingUp
                            // Start tracking all connected spatial controllers as soon
                            // as the user grants accessory-tracking authorization.
                            //trackAllConnectedSpatialControllers()
                            await self.initializeAr()
                        }
                    }
                }
#endif
            default:
                break
            }
        }
    }
    
    func updatePlane(_ anchor: PlaneAnchor) {
        lockPlaneAnchors()
        planeAnchors[anchor.id] = anchor
        planesDirty = true
        unlockPlaneAnchors()
    }

    func removePlane(_ anchor: PlaneAnchor) {
        lockPlaneAnchors()
        planeAnchors.removeValue(forKey: anchor.id)
        planesDirty = true
        unlockPlaneAnchors()
    }
    
    func lockPlaneAnchors() {
        objc_sync_enter(planeLock)
    }
    
    func unlockPlaneAnchors() {
         objc_sync_exit(planeLock)
    }
    
    func updateMesh(_ anchor: MeshAnchor) {
        lockMeshAnchors()
        meshAnchors[anchor.id] = anchor
        meshesDirty = true
        unlockMeshAnchors()
    }

    func removeMesh(_ anchor: MeshAnchor) {
        lockMeshAnchors()
        meshAnchors.removeValue(forKey: anchor.id)
        meshesDirty = true
        unlockMeshAnchors()
    }
    
    func lockMeshAnchors() {
        objc_sync_enter(meshLock)
    }
    
    func unlockMeshAnchors() {
         objc_sync_exit(meshLock)
    }
    
    func initializeAr() async  {
        print("initializeAr")
        
        objc_sync_enter(arkitLock)
        if self.arRunning {
            self.arSession.stop()
            self.arRunning = false
        }
        objc_sync_exit(arkitLock)
        
        lockPlaneAnchors()
        planeAnchors.removeAll()
        unlockPlaneAnchors()
        
        lockMeshAnchors()
        meshAnchors.removeAll()
        unlockMeshAnchors()
        
        worldTracking = WorldTrackingProvider()
        handTracking = HandTrackingProvider()
        sceneReconstruction = SceneReconstructionProvider()
        planeDetection =  PlaneDetectionProvider(alignments: [.horizontal, .vertical])

        var authStatus: [ARKitSession.AuthorizationType : ARKitSession.AuthorizationStatus] = [:]
#if XCODE_BETA_26
        if #available(visionOS 26.0, *) {
            authStatus = await arSession.requestAuthorization(for: [.handTracking, .worldSensing, .accessoryTracking])
        }
        else {
            authStatus = await arSession.requestAuthorization(for: [.handTracking, .worldSensing])
        }
#else
        authStatus = await arSession.requestAuthorization(for: [.handTracking, .worldSensing])
#endif

        // TODO: disconnects?
        if #available(visionOS 26.0, *) {
#if XCODE_BETA_26
            if AccessoryTrackingProvider.isSupported {
                print("AAAAAA accessories supported")
                
                //print(GCController.controllers())
                
                var accessories: [Accessory] = []
                for spatialController in GCController.spatialControllers() {
                    do {
                        let accessory = try await Accessory(device: spatialController)
                        accessories.append(accessory)
                    } catch {
                        print("Error during accessory initialization: \(error)")
                    }
                }
                for stylus in GCStylus.styli {
                    do {
                        let accessory = try await Accessory(device: stylus)
                        accessories.append(accessory)
                    } catch {
                        print("Error during accessory initialization: \(error)")
                    }
                }
                print("AAAAAA", accessories)
            
                self.accessoryTracking = AccessoryTrackingProvider(accessories: accessories)
            }
            else {
                print("AAAAAA accessories not supported")
            }
#endif
        }
        
        // TODO: check for authorization changes
        
        var trackingList: [any DataProvider] = [worldTracking]
        if authStatus[.handTracking] == .allowed {
            trackingList.append(handTracking)
        }
        if authStatus[.worldSensing] == .allowed {
            trackingList.append(sceneReconstruction)
            trackingList.append(planeDetection)
        }
#if XCODE_BETA_26
        if #available(visionOS 26.0, *) {
            if accessoryTracking == nil {
                print("Lost the race, accessoryTracking is nil!")
            }
            if authStatus[.accessoryTracking] != .allowed {
                print("Accessory tracking is disallowed.")
            }
            if authStatus[.accessoryTracking] == .allowed && accessoryTracking != nil {
                trackingList.append(accessoryTracking!)
            }
        }
#endif
        
        print(trackingList)
        
        objc_sync_enter(arkitLock)
        do {
            try await arSession.run(trackingList)
            self.arRunning = true
        } catch {
            fatalError("Failed to initialize ARSession")
        }
        objc_sync_exit(arkitLock)
        
        Task {
            await processReconstructionUpdates()
        }
        Task {
            await processPlaneUpdates()
        }
        Task {
            //await processWorldTrackingUpdates()
        }
        Task {
            //await processHandTrackingUpdates()
        }
        Task {
            //await processAccessoryTrackingUpdates()
        }
    }
    
    func processReconstructionUpdates() async {
        print("Processing mesh updates")
        for await update in sceneReconstruction.anchorUpdates {
            //let meshAnchor = update.anchor
            //print(meshAnchor.id, meshAnchor.originFromAnchorTransform)
            
            print(update.event, update.anchor.id, update.anchor.description)
            
            switch update.event {
            case .added, .updated:
                updateMesh(update.anchor)
            case .removed:
                updateMesh(update.anchor)
            }
        }
    }
    
    func processPlaneUpdates() async {
        print("Processing plane updates")
        for await update in planeDetection.anchorUpdates {
            print(update.event, update.anchor.surfaceClassification, update.anchor.id, update.anchor.description)
            
            switch update.event {
            case .added, .updated:
                updatePlane(update.anchor)
            case .removed:
                removePlane(update.anchor)
            }
        }
    }
}

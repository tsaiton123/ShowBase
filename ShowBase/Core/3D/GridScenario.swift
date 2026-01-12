import RealityKit
import UIKit

class GridScenario {
    static func createGrid() -> ModelEntity {
        // Create a large plane
        let mesh = MeshResource.generatePlane(width: 100, depth: 100)
        
        // Simple dark material for the "floor"
        var material = SimpleMaterial()
        material.color = .init(tint: .black)
        
        let entity = ModelEntity(mesh: mesh, materials: [material])
        
        // Create grid lines (simplified as a child entity with a texture or just lines)
        // For MVP, we'll try to create a grid texture or use lines.
        // Creating a texture procedurally is complex in pure Swift without assets.
        // Let's create a custom mesh of lines for the "game engine" look.
        
        let gridLines = createLineGrid()
        entity.addChild(gridLines)
        
        return entity
    }
    
    private static func createLineGrid() -> ModelEntity {
        var descriptor = MeshDescriptor()
        var positions: [SIMD3<Float>] = []
        var indices: [UInt32] = []
        
        let size: Int = 20 // 20x20 grid
        let spacing: Float = 1.0
        let offset = Float(size) * spacing / 2.0
        
        // Z lines
        for x in 0...size {
            let xPos = Float(x) * spacing - offset
            positions.append(SIMD3(xPos, 0.01, -offset))
            positions.append(SIMD3(xPos, 0.01, offset))
            
            let baseIndex = UInt32(positions.count - 2)
            indices.append(baseIndex)
            indices.append(baseIndex + 1)
        }
        
        // X lines
        for z in 0...size {
            let zPos = Float(z) * spacing - offset
            positions.append(SIMD3(-offset, 0.01, zPos))
            positions.append(SIMD3(offset, 0.01, zPos))
            
            let baseIndex = UInt32(positions.count - 2)
            indices.append(baseIndex)
            indices.append(baseIndex + 1)
        }
        
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.primitives = .lines(indices)
        
        let mesh = try! MeshResource.generate(from: [descriptor])
        
        var material = UnlitMaterial()
        material.color = .init(tint: .init(white: 0.3, alpha: 1.0))
        
        return ModelEntity(mesh: mesh, materials: [material])
    }
}

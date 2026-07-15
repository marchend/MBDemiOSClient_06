import SwiftUI

/// A regular hexagon `Shape` in flat-topped orientation.
///
/// Used as the background for the Acme Bank "A" logo on the login screen.
struct HexagonShape: Shape {

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2.0

        // Flat-topped hexagon: vertices at 0°, 60°, 120°, 180°, 240°, 300°.
        let vertices: [CGPoint] = (0..<6).map { index in
            let angleDegrees = 60.0 * Double(index)
            let angleRadians = angleDegrees * .pi / 180.0
            return CGPoint(
                x: centre.x + radius * cos(angleRadians),
                y: centre.y + radius * sin(angleRadians)
            )
        }

        var path = Path()
        path.move(to: vertices[0])
        for vertex in vertices.dropFirst() {
            path.addLine(to: vertex)
        }
        path.closeSubpath()
        return path
    }
}

#Preview {
    HexagonShape()
        .fill(Color.acmeNavy)
        .frame(width: 80, height: 80)
        .padding()
}

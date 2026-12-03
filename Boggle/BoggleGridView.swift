// =============================================================
// BoggleGridView.swift
// =============================================================

import SwiftUI

struct BoggleGridView: View {
    let grid: [[String]]
    let selectedLetters: [Position]
    var onSelect: ((Position) -> Void)? = nil
    @State private var dragOrigin: Position?
    @State private var lastDraggedPosition: Position?

    var body: some View {
        let dimension = max(grid.count, 1)
        let spacing: CGFloat = dimension == 5 ? 8 : 10
        let padding: CGFloat = dimension == 5 ? 18 : 20
        let margins = 2 * padding + CGFloat(dimension - 1) * spacing

        GeometryReader { proxy in
            let positions = grid.indices.flatMap { row in
                grid[row].indices.map { Position(row: row, col: $0) }
            }
            let tileSize = max(0, (proxy.size.width - margins) / CGFloat(dimension))
            let columns = Array(repeating: GridItem(.fixed(tileSize), spacing: spacing), count: dimension)
            let layout = BoardLayout(
                boardSize: proxy.size,
                dimension: dimension,
                tileSize: tileSize,
                spacing: spacing,
                padding: padding
            )

            let board = ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.18, green: 0.37, blue: 0.44).opacity(0.14),
                                Color.white.opacity(0.82)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(Color.white.opacity(0.72), lineWidth: 1.2)
                    )

                LazyVGrid(columns: columns, spacing: spacing) {
                    ForEach(positions, id: \.self) { position in
                        let selectionIndex = selectedLetters.firstIndex(of: position)

                        let tile = BoggleTile(
                            letter: grid[position.row][position.col],
                            tileSize: tileSize,
                            selectionIndex: selectionIndex
                        )
                        .contentShape(Rectangle())
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(grid[position.row][position.col]) tile, row \(position.row + 1), column \(position.col + 1)")
                        .accessibilityValue(
                            selectionIndex.map { "Selected, step \($0 + 1)" } ?? "Not selected"
                        )
                        .accessibilityIdentifier("boardTile_\(position.row)_\(position.col)")

                        if let onSelect {
                            tile
                                .onTapGesture { onSelect(position) }
                                .accessibilityAddTraits(.isButton)
                                .accessibilityAction { onSelect(position) }
                        } else {
                            tile.accessibilityAddTraits(.isStaticText)
                        }
                    }
                }
                .padding(padding)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .contentShape(Rectangle())
            if let onSelect {
                board.highPriorityGesture(
                    DragGesture(minimumDistance: 6, coordinateSpace: .local)
                        .onChanged { value in
                            handleDragChange(value, layout: layout, onSelect: onSelect)
                        }
                        .onEnded { _ in
                            dragOrigin = nil
                            lastDraggedPosition = nil
                        }
                )
            } else {
                board
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 84 * CGFloat(dimension) + margins)
        .frame(maxWidth: .infinity)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func handleDragChange(_ value: DragGesture.Value, layout: BoardLayout, onSelect: (Position) -> Void) {
        guard let startPosition = layout.position(at: value.startLocation) else { return }

        if dragOrigin == nil {
            dragOrigin = startPosition
            lastDraggedPosition = startPosition

            if selectedLetters.last != startPosition {
                onSelect(startPosition)
            }
        }

        guard let currentPosition = layout.position(at: value.location) else { return }
        guard currentPosition != lastDraggedPosition else { return }

        lastDraggedPosition = currentPosition
        onSelect(currentPosition)
    }

}

private struct BoardLayout {
    let boardSize: CGSize
    let dimension: Int
    let tileSize: CGFloat
    let spacing: CGFloat
    let padding: CGFloat

    private var renderedSide: CGFloat {
        (tileSize * CGFloat(dimension)) + (spacing * CGFloat(dimension - 1)) + (padding * 2)
    }

    private var origin: CGPoint {
        CGPoint(
            x: (boardSize.width - renderedSide) / 2 + padding,
            y: (boardSize.height - renderedSide) / 2 + padding
        )
    }

    func position(at location: CGPoint) -> Position? {
        let localX = location.x - origin.x
        let localY = location.y - origin.y

        guard localX >= 0, localY >= 0 else { return nil }

        let step = tileSize + spacing
        let col = Int(localX / step)
        let row = Int(localY / step)

        guard row < dimension, col < dimension else { return nil }
        guard localX.truncatingRemainder(dividingBy: step) <= tileSize else { return nil }
        guard localY.truncatingRemainder(dividingBy: step) <= tileSize else { return nil }

        return Position(row: row, col: col)
    }
}

private struct BoggleTile: View {
    let letter: String
    let tileSize: CGFloat
    let selectionIndex: Int?

    private var isSelected: Bool {
        selectionIndex != nil
    }

    var body: some View {
        let tileShape = RoundedRectangle(cornerRadius: min(20, tileSize * 0.30), style: .continuous)
        ZStack {
            tileShape
                .fill(
                    LinearGradient(
                        colors: isSelected
                            ? [
                                Color(red: 0.16, green: 0.48, blue: 0.43),
                                Color(red: 0.11, green: 0.33, blue: 0.38)
                            ]
                            : [
                                Color.white,
                                Color(red: 0.85, green: 0.91, blue: 0.96)
                            ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    tileShape
                        .stroke(
                            isSelected
                                ? Color.white.opacity(0.76)
                                : Color(red: 0.28, green: 0.42, blue: 0.52).opacity(0.14),
                            lineWidth: isSelected ? 2 : 1
                        )
                )

            Text(letter)
                .font(.system(size: tileSize * 0.42, weight: .black, design: .rounded))
                .foregroundStyle(isSelected ? Color.white : Color(red: 0.12, green: 0.22, blue: 0.30))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .offset(y: min(3, max(0, (48 - tileSize) * 0.2)))
        }
        .overlay(alignment: .topLeading) {
            if let selectionIndex {
                Text("\(selectionIndex + 1)")
                    .font(.system(size: max(10, tileSize * 0.13 + 2), weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color.white)
                    .padding(.top, min(7, tileSize * 0.08))
                    .padding(.leading, min(8, tileSize * 0.14))
            }
        }
        .frame(width: tileSize, height: tileSize)
        .shadow(
            color: Color.black.opacity(isSelected ? 0.20 : 0.08),
            radius: isSelected ? 16 : 10,
            x: 0,
            y: isSelected ? 12 : 8
        )
        .scaleEffect(isSelected ? 1.03 : 1)
        .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isSelected)
    }
}

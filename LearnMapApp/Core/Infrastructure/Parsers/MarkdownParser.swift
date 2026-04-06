import Foundation

struct MarkdownParser: DocumentParser {
    func prepareDocument(
        id: EntityID,
        from sourceURL: URL,
        projectID: EntityID,
        createdAt: ISODateString
    ) async throws -> Document {
        let content = try String(contentsOf: sourceURL, encoding: .utf8)
        let outlineTree = makeOutline(from: content)
        let parsedBlocks = makeBlocks(from: content)
        let fileResourceValues = try? sourceURL.resourceValues(forKeys: [.fileSizeKey])

        let document = MarkdownDocument(
            id: id,
            projectId: projectID,
            title: outlineTree.first?.text ?? sourceURL.deletingPathExtension().lastPathComponent,
            fileName: sourceURL.lastPathComponent,
            filePath: sourceURL.path,
            status: .imported,
            fileSize: fileResourceValues?.fileSize.map(Double.init),
            mimeType: "text/markdown",
            outlineTree: outlineTree.isEmpty ? nil : outlineTree,
            parsedBlocks: parsedBlocks.isEmpty ? nil : parsedBlocks,
            annotationIds: [],
            createdAt: createdAt,
            updatedAt: createdAt
        )

        return .markdown(document)
    }

    private func makeOutline(from content: String) -> [MarkdownOutlineItem] {
        content
            .components(separatedBy: .newlines)
            .enumerated()
            .compactMap { index, line in
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix("#") else {
                    return nil
                }

                let level = trimmed.prefix { $0 == "#" }.count
                let text = trimmed.drop { $0 == "#" || $0 == " " }

                guard text.isEmpty == false else {
                    return nil
                }

                return MarkdownOutlineItem(
                    id: "heading-\(index)",
                    text: String(text),
                    level: level
                )
            }
    }

    private func makeBlocks(from content: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        var isInsideCodeFence = false

        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.isEmpty == false else {
                continue
            }

            let nextBlock: MarkdownBlock
            if trimmed.hasPrefix("```") {
                isInsideCodeFence.toggle()
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .code,
                    text: trimmed,
                    headingLevel: nil,
                    order: blocks.count
                )
            } else if isInsideCodeFence {
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .code,
                    text: line,
                    headingLevel: nil,
                    order: blocks.count
                )
            } else if trimmed.hasPrefix("#") {
                let level = trimmed.prefix { $0 == "#" }.count
                let text = trimmed.drop { $0 == "#" || $0 == " " }
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .heading,
                    text: String(text),
                    headingLevel: level,
                    order: blocks.count
                )
            } else if trimmed == "---" || trimmed == "***" {
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .hr,
                    text: trimmed,
                    headingLevel: nil,
                    order: blocks.count
                )
            } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .list,
                    text: trimmed,
                    headingLevel: nil,
                    order: blocks.count
                )
            } else if trimmed.hasPrefix(">") {
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .blockquote,
                    text: trimmed,
                    headingLevel: nil,
                    order: blocks.count
                )
            } else {
                nextBlock = MarkdownBlock(
                    id: "block-\(blocks.count)",
                    type: .paragraph,
                    text: line,
                    headingLevel: nil,
                    order: blocks.count
                )
            }

            blocks.append(nextBlock)
        }

        return blocks
    }
}

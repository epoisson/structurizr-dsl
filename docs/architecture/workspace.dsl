workspace "Structurizr DSL Tools" "Independent TypeScript tooling for parsing, resolving, viewing and exporting Structurizr DSL workspaces." {
    !identifiers hierarchical

    model {
        developer = person "Developer / Architect" "Creates and maintains Structurizr DSL workspaces."
        terminalUser = person "CLI User" "Validates, resolves, renders and exports DSL files from a terminal."
        vscodeUser = person "VS Code User" "Edits DSL files with language support, preview and export commands."

        vscode = softwareSystem "Visual Studio Code" "Hosts the Structurizr DSL extension." "External"
        filesystem = softwareSystem "Local File System" "Stores DSL workspaces, included fragments and exported diagrams." "External"
        remoteHttps = softwareSystem "Remote HTTPS Source" "Optionally supplies remote DSL fragments when explicitly enabled in the extension." "External"
        plantuml = softwareSystem "PlantUML" "Optionally validates generated PlantUML diagrams during development and release." "External"
        mermaid = softwareSystem "Mermaid" "Optionally validates generated Mermaid diagrams during development and release." "External"

        tools = softwareSystem "Structurizr DSL Tools" "Dependency-free TypeScript implementation of Structurizr DSL parsing, resolution, viewing, exporting, CLI and VS Code tooling." {

            core = container "Core Library" "Tokenizes, preprocesses, parses and resolves DSL text into a JSON-serializable workspace model." "TypeScript, Node.js-independent" {
                tokenizer = component "Tokenizer" "Converts DSL source into tokens, comments and lexical diagnostics without throwing." "TypeScript"
                preprocessor = component "Preprocessor" "Applies constants, variables, substitutions and file, directory or optional HTTPS includes." "TypeScript"
                parser = component "Parser" "Builds an error-tolerant syntax tree using context-specific grammar tables." "TypeScript"
                grammar = component "Grammar Inventory" "Defines contexts, keywords, operators, argument arity and enum values used by parser and editor tooling." "TypeScript"
                resolver = component "Workspace Resolver" "Builds elements, relationships, deployment instances, styles, configuration and resolved views." "TypeScript"
                query = component "Workspace Index" "Provides read-only lookup of resolved elements, relationships, children and view contents." "TypeScript"
                asyncLoader = component "Async Include Loader" "Adapts asynchronous hosts to the synchronous preprocessing pipeline through a cache." "TypeScript"
            }

            viewer = container "SVG Viewer" "Computes diagram structure and layout, then renders resolved views as standalone interactive SVG." "TypeScript, SVG" {
                structure = component "View Structure" "Creates boundaries, deployment nesting and drawing-order edges from resolved views." "TypeScript"
                layout = component "Layered Layout Engine" "Positions nested nodes and relationship waypoints using a dependency-free layered layout algorithm." "TypeScript"
                renderer = component "SVG Renderer" "Applies styles and terminology and emits SVG with clickable element and relationship metadata." "TypeScript, SVG"
            }

            exporters = container "Diagram Exporters" "Exports resolved views to PlantUML or Mermaid using shared view structure and style resolution." "TypeScript" {
                common = component "Export Utilities" "Creates safe aliases and shared element, style and text conventions." "TypeScript"
                c4Exporter = component "Shared C4 Emitter" "Produces C4-PlantUML or Mermaid C4 syntax from the same resolved view." "TypeScript"
                plantumlExporter = component "PlantUML Exporter" "Produces C4-PlantUML or plain PlantUML documents." "TypeScript"
                mermaidExporter = component "Mermaid Exporter" "Produces Mermaid flowchart or Mermaid C4 documents." "TypeScript"
            }

            cli = container "Command-line Interface" "Provides check, summary, parse, resolve, SVG and export commands over local DSL files." "Node.js 18+, JavaScript" {
                cliRunner = component "Command Runner" "Parses command options, loads workspaces, reports diagnostics and invokes rendering or export operations." "TypeScript compiled to JavaScript"
                nodeIo = component "Node I/O Adapter" "Supplies file, directory, environment, stdin and stdout access to the command runner." "Node.js"
            }

            extension = container "VS Code Extension" "Adds DSL language support, include-aware analysis, diagram preview and diagram export commands." "VS Code Extension, TypeScript" {
                adapter = component "VS Code Adapter" "Registers language providers, commands, diagnostics, file watchers and the preview webview." "VS Code API"
                analysisService = component "Analysis Service" "Loads workspaces and included files, tracks dependencies and publishes per-file diagnostics." "TypeScript"
                languageFeatures = component "Language Features" "Provides outline, folding, hover, completion, go-to-definition and document links." "TypeScript"
                preview = component "Preview Webview" "Displays SVG views with selection, pan, zoom and click-to-source navigation." "HTML, CSS, JavaScript"
                exportCommands = component "Export Commands" "Coordinates view and format selection, save, copy and open actions." "TypeScript"
                textMateGrammar = component "TextMate Grammar" "Provides generated syntax highlighting for .dsl files." "JSON"
            }
        }

        developer -> tools "Builds, tests and releases"

        terminalUser -> tools.cli "Runs commands" "Command line"

        vscodeUser -> vscode "Edits .dsl files and invokes extension commands"
        vscode -> tools.extension "Activates and hosts"

        tools.cli -> tools.core "Loads, parses and resolves DSL workspaces"
        tools.cli -> tools.viewer "Renders SVG views"
        tools.cli -> tools.exporters "Exports PlantUML and Mermaid"
        tools.cli -> filesystem "Reads DSL files and writes generated output" "Node.js file APIs"

        tools.core -> filesystem "Reads local included files through a host adapter"

        tools.extension -> tools.core "Analyses DSL documents and included fragments"
        tools.extension -> tools.viewer "Renders preview and SVG exports"
        tools.extension -> tools.exporters "Produces PlantUML and Mermaid"
        tools.extension -> vscode "Uses editor, diagnostics, webview, clipboard and workspace APIs" "VS Code API"
        tools.extension -> filesystem "Reads included files and saves exports" "VS Code workspace.fs"
        tools.extension -> remoteHttps "Fetches remote includes only when explicitly enabled" "HTTPS"
        tools.extension -> vscodeUser "Displays diagnostics, previews and export results"

        tools.exporters -> tools.viewer "Reuses resolved view hierarchy, edges and style resolution"
        tools.exporters -> plantuml "Generated output can be validated by the real parser" "PlantUML text"
        tools.exporters -> mermaid "Generated output can be validated by the real parser" "Mermaid text"

        tools.core.preprocessor -> tools.core.tokenizer "Tokenizes included files"
        tools.core.parser -> tools.core.preprocessor "Consumes preprocessed tokens"
        tools.core.parser -> tools.core.grammar "Uses context-specific keyword and arity tables"
        tools.core.resolver -> tools.core.parser "Consumes the syntax tree"
        tools.core.query -> tools.core.resolver "Indexes the resolved workspace"
        tools.core.asyncLoader -> tools.core.preprocessor "Supplies cached include content"

        tools.viewer.renderer -> tools.viewer.structure "Gets hierarchy and drawing edges"
        tools.viewer.renderer -> tools.viewer.layout "Gets node positions and edge waypoints"

        tools.exporters.c4Exporter -> tools.exporters.common "Uses aliases and formatting conventions"
        tools.exporters.plantumlExporter -> tools.exporters.c4Exporter "Uses shared C4 emission for C4 flavour"
        tools.exporters.mermaidExporter -> tools.exporters.c4Exporter "Uses shared C4 emission for C4 flavour"
        tools.exporters.plantumlExporter -> tools.exporters.common "Uses shared export utilities"
        tools.exporters.mermaidExporter -> tools.exporters.common "Uses shared export utilities"

        tools.cli.cliRunner -> tools.cli.nodeIo "Uses host I/O abstraction"

        tools.extension.adapter -> tools.extension.analysisService "Requests document analysis"
        tools.extension.adapter -> tools.extension.languageFeatures "Registers language features"
        tools.extension.adapter -> tools.extension.preview "Hosts and updates the preview"
        tools.extension.adapter -> tools.extension.exportCommands "Registers export commands"

        tools.extension.analysisService -> tools.core.asyncLoader "Loads include-aware workspaces asynchronously"
        tools.extension.languageFeatures -> tools.core "Uses grammar, syntax tree and resolved model"
        tools.extension.preview -> tools.viewer "Renders the selected view as SVG"
        tools.extension.exportCommands -> tools.viewer "Exports SVG"
        tools.extension.exportCommands -> tools.exporters "Exports PlantUML and Mermaid"
        tools.extension.textMateGrammar -> tools.core.grammar "Is generated from the grammar inventory"
    }

    views {
        systemContext tools "SystemContext" "Users and external systems interacting with Structurizr DSL Tools." {
            include *
            autoLayout lr
        }

        container tools "Containers" "The main runtime and distributable parts of the monorepo." {
            include *
            autoLayout lr
        }

        component tools.core "CoreComponents" "Core parsing and resolution pipeline." {
            include *
            autoLayout lr
        }

        component tools.viewer "ViewerComponents" "View structure, layered layout and SVG rendering." {
            include *
            autoLayout lr
        }

        component tools.exporters "ExporterComponents" "PlantUML and Mermaid export architecture." {
            include *
            autoLayout lr
        }

        component tools.cli "CliComponents" "Command processing and Node.js I/O integration." {
            include *
            autoLayout lr
        }

        component tools.extension "ExtensionComponents" "VS Code integration, language features, preview and export." {
            include *
            autoLayout lr
        }

        dynamic tools "CliCheckFlow" "How the CLI checks a DSL workspace." {
            terminalUser -> tools.cli "Runs structurizr-dsl check"
            tools.cli -> filesystem "Reads the root DSL file"
            tools.cli -> tools.core "Loads and resolves the workspace"
            tools.core -> filesystem "Reads local included files through the host adapter"
            tools.core -> tools.cli "Returns diagnostics and a partial or complete workspace"
            tools.cli -> terminalUser "Prints diagnostics and returns an exit code"
            autoLayout lr
        }

        dynamic tools "ExtensionPreviewFlow" "How a DSL document is analysed and previewed in VS Code." {
            vscodeUser -> vscode "Opens or edits a DSL file"
            vscode -> tools.extension "Raises document events"
            tools.extension -> filesystem "Reads included DSL fragments"
            tools.extension -> tools.core "Parses and resolves the workspace"
            tools.extension -> tools.viewer "Renders the selected view"
            tools.viewer -> tools.extension "Returns standalone SVG"
            tools.extension -> vscodeUser "Displays diagnostics and interactive preview"
            autoLayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #08427b
                color #ffffff
            }

            element "Software System" {
                background #1168bd
                color #ffffff
            }

            element "Container" {
                background #438dd5
                color #ffffff
            }

            element "Component" {
                background #85bbf0
                color #000000
            }

            element "External" {
                background #999999
                color #ffffff
            }

            relationship "Relationship" {
                color #707070
                thickness 2
            }
        }
    }
}
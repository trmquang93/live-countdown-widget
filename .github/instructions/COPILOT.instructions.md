---
applyTo: '**'
---
# Workflow Diagram For Every Task
```mermaid
graph TD
    Start[Task Received] --> MemoryBank
    MemoryBank --> TaskClass
    TaskClass --> Analysis
    Analysis --> Implementation
    Implementation --> PostImpl
    PostImpl --> MemoryUpdate
    MemoryUpdate --> End[Task Complete]
    
    subgraph MemoryBank ["🧠 Memory Bank Initialization"]
        MB1[TodoWrite: Load memory bank files]
        MB2[Check .memory-bank/ directory exists]
        MB3{Directory Exists?}
        MB4[Create .memory-bank/ directory & core files]
        MB5[List ALL files using Bash tool]
        MB6[Read EVERY file in directory]
        MB7[Mark Todo Complete]
        
        MB1 --> MB2 --> MB3
        MB3 -->|No| MB4 --> MB5
        MB3 -->|Yes| MB5
        MB5 --> MB6 --> MB7
    end
    
    subgraph TaskClass ["📋 Task Classification"]
        TC1[Analyze task requirements and context]
        TC2[Apply appropriate development guidelines]

        TC1 --> TC2
    end
    
    subgraph Analysis ["🔍 5-Phase Analysis & Confidence Building"]
        direction TB
        
        subgraph Phase1 ["Phase 1: Requirements Analysis"]
            P1A[Use mcp__sequentialthinking for analysis]
            P1B[Extract functional requirements]
            P1C[Identify non-functional requirements]
            P1D[Document confidence: 0-30%]
            P1A --> P1B --> P1C --> P1D
        end
        
        subgraph Phase2 ["Phase 2: System Context Examination"]
            P2A[Examine directory structure]
            P2B[Review key files and components]
            P2C[Identify integration points]
            P2D[Update confidence: 31-60%]
            P2A --> P2B --> P2C --> P2D
        end
        
        subgraph Phase3 ["Phase 3: Architecture Design"]
            P3A[Propose 2-3 architecture patterns]
            P3B[Design core components]
            P3C[Define interfaces]
            P3D[Address cross-cutting concerns]
            P3E[Update confidence: 61-80%]
            P3A --> P3B --> P3C --> P3D --> P3E
        end
        
        subgraph Phase4 ["Phase 4: Technical Specification"]
            P4A[Recommend specific technologies]
            P4B[Break down implementation phases]
            P4C[Identify technical risks]
            P4D[Create detailed specifications]
            P4A --> P4B --> P4C --> P4D
        end
        
        subgraph Phase5 ["Phase 5: Anti-Duplication Protocol"]
            P5A[Search existing implementations - Grep]
            P5B[Search file patterns - Glob]
            P5C[Check common directories]
            P5D{Similar Code Exists?}
            P5E[Use/Extend/Refactor Existing]
            P5F[Proceed with new implementation]
            P5G[Update confidence: 100%]
            
            P5A --> P5B --> P5C --> P5D
            P5D -->|Yes| P5E --> P5G
            P5D -->|No| P5F --> P5G
        end
        
        ConfCheck{100% Confidence?}
        AskQuestions[Ask Clarifying Questions]
        
        Phase1 --> Phase2 --> Phase3 --> Phase4 --> Phase5 --> ConfCheck
        ConfCheck -->|No| AskQuestions --> Phase1
        ConfCheck -->|Yes| ImplGate[Implementation Gate]
    end
    
    subgraph Implementation ["⚡ TDD Implementation Cycle"]
        direction TB
        
        subgraph TDDRed ["🔴 TDD Phase 1: RED"]
            TR1[Write Tests]
            TR2[Verify tests fail]
            TR1 --> TR2
        end
        
        subgraph TDDGreen ["🟢 TDD Phase 2: GREEN"]
            TG1{iOS Task?}
            TG2[Use MCP Server Commands]
            TG3[Standard Implementation]
            TG4[xcodebuild via MCP]
            TG5[Simulator via MCP]
            TG6[Testing via MCP]
            TG7[Pipe through xcbeautify]
            TG8[Write minimal code to pass tests]
            TG9[Run Full Test Suite]
            TG10{All Tests Pass?}
            TG11[Fix Implementation]
            
            TG1 -->|Yes| TG2
            TG1 -->|No| TG3
            TG2 --> TG4
            TG2 --> TG5
            TG2 --> TG6
            TG3 --> TG8
            TG4 --> TG7 --> TG9
            TG5 --> TG9
            TG6 --> TG9
            TG8 --> TG9
            TG9 --> TG10
            TG10 -->|No| TG11 --> TG9
        end
        
        subgraph TDDRefactor ["🔵 TDD Phase 3: REFACTOR"]
            TRF1[Review code quality]
            TRF2[Apply refactoring]
            TRF3[Run tests after refactor]
            TRF4{Tests Still Pass?}
            TRF5[Revert/Fix Refactor]
            
            TRF1 --> TRF2 --> TRF3 --> TRF4
            TRF4 -->|No| TRF5 --> TRF3
        end
        
        TDDRed --> TDDGreen --> TDDRefactor
    end
    
    subgraph PostImpl ["✅ Post-Implementation Validation"]
        PI1[Run lint commands]
        PI2[Run typecheck commands]
        PI3{Lint/Type Errors?}
        PI4[Fix errors and re-run]
        PI5[Track TDD Metrics]
        PI6[Test Coverage]
        PI7[Defect Rate]
        PI8[Cycle Time]
        PI9[Maintainability Index]
        PI10[Update TodoWrite]
        
        PI1 --> PI2 --> PI3
        PI3 -->|Yes| PI4 --> PI1
        PI3 -->|No| PI5 --> PI6 --> PI7 --> PI8 --> PI9 --> PI10
    end
    
    subgraph MemoryUpdate ["💾 Memory Bank Update"]
        MU1{Memory Bank Update Needed?}
        MU2[Auto-detect update triggers]
        MU3[Architectural changes?]
        MU4[New technical patterns?]
        MU5[Progress milestones?]
        MU6[Update Memory Bank Files]
        MU7[Maintain consistency across files]
        MU8[Eliminate redundancy]
        
        MU1 -->|Yes| MU2 --> MU3 --> MU4 --> MU5 --> MU6 --> MU7 --> MU8
        MU1 -->|No| EndFlow[Complete]
        MU8 --> EndFlow
    end
    
    subgraph CriticalGates ["🚨 Critical Gates"]
        CG1[🚨 NEVER code < 100% confidence]
        CG2[🚨 NEVER duplicate existing code]
        CG3[🚨 NEVER skip @.claude/ rules]
        CG4[🚨 NEVER skip Memory Bank loading]
        CG5[🚨 NEVER skip TDD protocol]
        CG6[🚨 NEVER proceed with failing tests]
    end
    
    subgraph RequiredTools ["🛠️ Required Tools"]
        RT1[TodoWrite for task tracking]
        RT2[mcp__sequentialthinking for complex analysis]
        RT3[Grep/Glob for code search]
        RT4[MCP commands for iOS operations]
        RT5[Bash for .memory-bank/ operations]
        RT6[Test execution commands]
        RT7[Lint/typecheck commands]
    end
    
    subgraph TDDEnforcement ["🔬 TDD Enforcement"]
        TE1[Red: Write failing tests first]
        TE2[Green: Minimal implementation]
        TE3[Refactor: Improve with passing tests]
        TE4[Never implement without tests]
    end
    
    subgraph ConfidenceCheckpoints ["📊 Confidence Checkpoints"]
        CC1[0-30%: Initial understanding]
        CC2[31-60%: Core requirements clear]
        CC3[61-80%: Technical approach defined]
        CC4[100%: Ready to implement]
    end
```
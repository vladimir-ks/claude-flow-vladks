# Build Process Documentation

## 📊 Build System Overview

### Build Tool: SWC (Speedy Web Compiler)
**Why SWC instead of TypeScript?**
- **10-20x faster** than tsc (TypeScript compiler)
- Written in Rust, highly optimized
- Compatible with TypeScript
- Transpiles but doesn't type-check (use `tsc --noEmit` separately)

### Build Configuration (.swcrc)
*See .swcrc file in repository root*

---

## 🔨 Build Scripts Breakdown

### Main Build Command
```bash
npm run build
```

**Executes 5 steps** in sequence:
```bash
npm run clean &&
npm run update-version &&
npm run build:esm &&
npm run build:cjs &&
npm run build:binary
```

### Step-by-Step Analysis

#### Step 1: Clean
```bash
npm run clean
# Executes: rm -rf dist dist-cjs
```
**Purpose**: Remove previous build outputs
**Output**: Empty dist/ and dist-cjs/ directories deleted

#### Step 2: Update Version
```bash
npm run update-version
# Executes: node scripts/update-bin-version.js
```
**Purpose**: Sync version number across files
**Updates**:
- bin/claude-flow.js
- Other version references
**Current Version**: 2.5.0-alpha.131

#### Step 3: Build ESM (ES Modules)
```bash
npm run build:esm
# Executes: swc src -d dist --config-file .swcrc
```
**Input**: `src/` directory (TypeScript files)
**Output**: `dist/` directory (JavaScript ES modules)
**Configuration**: Uses .swcrc settings

**Result**:
- src/**/*.ts → dist/**/*.js
- Preserves directory structure
- ES module format (import/export)

#### Step 4: Build CJS (CommonJS)
```bash
npm run build:cjs
# Executes: swc src -d dist-cjs --config-file .swcrc
```
**Input**: `src/` directory (TypeScript files)
**Output**: `dist-cjs/` directory (JavaScript CommonJS)

**Result**:
- src/**/*.ts → dist-cjs/**/*.js
- CommonJS format (require/module.exports)
- Compatibility with older Node.js systems

#### Step 5: Build Binary
```bash
npm run build:binary
# Executes: pkg dist/src/cli/main.js --targets node18-linux-x64,node18-macos-x64,node18-win-x64 --output bin/claude-flow
```
**Tool**: `pkg` (vercel's packaging tool)
**Input**: `dist/src/cli/main.js`
**Output**: `bin/claude-flow` (3 platform binaries)

**Targets**:
- node18-linux-x64 (Linux 64-bit)
- node18-macos-x64 (macOS 64-bit, Intel/Rosetta)
- node18-win-x64 (Windows 64-bit)

**Note**: According to package.json:181-186, pkg targets are actually node20, not node18:
- node20-linux-x64
- node20-macos-x64
- node20-win-x64

---

## 📁 Build Outputs

### Directory Structure After Build

```
claude-flow/
├── dist/                    # ESM build
│   ├── src/
│   │   ├── cli/
│   │   │   └── main.js      # Main entry point
│   │   ├── core/
│   │   ├── agents/
│   │   └── ...
│   └── ... (mirrors src/ structure)
│
├── dist-cjs/                # CommonJS build
│   └── ... (same structure as dist/)
│
├── bin/                     # Binaries
│   ├── claude-flow          # Platform-specific binaries
│   ├── claude-flow.js       # Node.js entry point
│   └── ... (other executables)
│
└── src/                     # Source (TypeScript)
    └── ... (original source code)
```

### Entry Points

**Primary Entry**: `bin/claude-flow.js`
```json
"bin": {
  "claude-flow": "bin/claude-flow.js"
}
```

**Module Entry**: `cli.mjs`
```json
"main": "cli.mjs"
```

---

## 🔧 Build Dependencies

### Required Dependencies (devDependencies)

#### Build Tools
- **@swc/cli** (^0.7.8) - SWC command-line interface
- **@swc/core** (^1.13.19) - SWC transpiler core
- **pkg** (^5.8.1) - Binary packaging tool
- **typescript** (^5.9.2) - For type definitions

#### Testing Tools
- **jest** (^29.7.0) - Test runner
- **ts-jest** (^29.4.0) - TypeScript preprocessor for Jest

#### Development Tools
- **tsx** (^4.6.2) - TypeScript execution for dev
- **eslint** (^8.57.1) - Linting
- **prettier** (^3.1.1) - Code formatting

### Optional Dependencies
- **better-sqlite3** (^12.2.0) - SQLite database
- **node-pty** (^1.0.0) - Pseudo-terminal
- **diskusage** (^1.1.3) - Disk usage stats

**Note**: These fail gracefully if not installed (platform-dependent)

---

## ⏱️ Build Performance

### Estimated Build Times
*To be measured during Phase 2 testing*

**Expected**:
- Clean: < 1 second
- Update version: < 1 second
- Build ESM: 5-15 seconds (SWC is fast)
- Build CJS: 5-15 seconds
- Build binary: 30-60 seconds (pkg is slow)

**Total**: ~1-2 minutes

**Factors**:
- CPU speed
- Number of files (~hundreds in src/)
- First build vs incremental
- Binary packaging is slowest step

---

## 📦 What Gets Packaged (npm publish)

From package.json "files" array:

### Included in npm package:
```json
"files": [
  "cli.js",                  // Entry point
  "bin/claude-flow.js",      // CLI executable
  "bin/claude-flow",         // Binary (multi-platform)
  "bin/claude-flow-dev",
  "bin/claude-flow-pkg.js",
  "bin/claude-flow-swarm*",  // Swarm executables
  "dist/",                   // Built JavaScript (ESM)
  "src/",                    // Source TypeScript
  ".claude/",                // Agent definitions
  "docker-test/",
  "scripts/",                // Helper scripts
  "README.md",
  "LICENSE",
  "CHANGELOG.md",
  "DOCKER_TEST_REPORT.md"
]
```

### NOT Included:
- `dist-cjs/` - Not in files list (why?)
- `node_modules/` - Never packaged
- `.git/` - Never packaged
- Test files - Not in files list
- vladks/ - Our custom directory (not in upstream)

---

## 🔍 Build Validation

### How to Verify Build Success

#### 1. Check Outputs Exist
```bash
ls -la dist/src/cli/main.js
ls -la dist-cjs/src/cli/main.js
ls -la bin/claude-flow
```

#### 2. Test Built Binary
```bash
./bin/claude-flow --version
# Should output: 2.5.0-alpha.131
```

#### 3. Test as Module
```bash
node -e "import('./dist/src/cli/main.js').then(console.log)"
# Should not error
```

#### 4. Run Tests (if implemented)
```bash
npm test
```

---

## 🚨 Common Build Issues

### Issue 1: SWC Not Found
**Error**: `swc: command not found`
**Solution**: `npm install` to install devDependencies

### Issue 2: pkg Hangs on Binary Build
**Symptom**: Binary build step takes forever
**Cause**: pkg needs to download Node.js binaries first time
**Solution**: Wait patiently, or skip binary build:
```bash
npm run clean && npm run build:esm && npm run build:cjs
```

### Issue 3: TypeScript Errors
**Error**: Type errors during build
**Note**: SWC doesn't type-check, it just transpiles
**Solution**: Run type-check separately:
```bash
npm run typecheck  # tsc --noEmit
```

### Issue 4: Optional Dependencies Fail
**Error**: better-sqlite3 or node-pty build fails
**Impact**: Minimal - they're optional
**Solution**: Ignore, or install build tools for your platform

---

## 🔄 Alternative Build Commands

### Fast Development Build (Skip Binaries)
```bash
npm run build:ts
# Runs: build:esm + build:cjs
# Skips: binary packaging
# Time: ~30 seconds
```

### Dev Mode (Watch & Rebuild)
```bash
npm run dev:build
# Runs: tsc --watch
# Auto-rebuilds on file changes
```

### Type Check Only (No Build)
```bash
npm run typecheck
# Runs: tsc --noEmit
# Validates types without transpiling
```

---

## 📊 Build Output Sizes
*To be measured during Phase 2*

**Expected**:
- dist/ - ~10-20 MB (JavaScript + source maps?)
- dist-cjs/ - ~10-20 MB
- bin/claude-flow - ~50-80 MB per platform (bundled Node.js)

---

## 🎯 vladks Build Considerations

### For Local Development:
**Fastest build**:
```bash
npm run clean && npm run build:esm
# Then use: node dist/src/cli/main.js
# Skip CJS and binaries
```

### For Testing in Other Projects:
**Need both formats**:
```bash
npm run build:ts
# ESM for modern Node.js
# CJS for compatibility
```

### For Distribution:
**Full build including binaries**:
```bash
npm run build
# Creates standalone executables
```

---

## 🔗 Integration with vladks Workflow

### Build Before Install
Any installation method requires build first:
```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm install  # Install dependencies
npm run build  # Build from source
```

### Build Caching
Once built, can reuse unless source changes:
```bash
# Check if build exists
if [ -d "dist" ]; then
  echo "Build exists, reusing"
else
  echo "Building..."
  npm run build
fi
```

### Build for Multiple Projects
One build serves all installations:
```bash
# Build once in fork
npm run build

# Install in multiple projects
cd ~/project1 && npm link claude-flow
cd ~/project2 && npm link claude-flow
# Both use same build
```

---

## 📝 Notes for Investigation 03 (Build & Packaging)

This documentation will be reused when designing:
- Custom build process with vladks patches
- Package creation with vladks features
- Optimized builds (minimal, api-free)

**Key Insights**:
- SWC is very fast, can run frequently
- Binary packaging is slow, skip for development
- Both ESM and CJS needed for compatibility
- dist/ is sufficient for most use cases

---

**Last Updated**: 2025-10-08
**Phase**: 1.1 - Build Process Documentation
**Next**: Test actual build in Phase 2

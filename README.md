# mise-xspec

A mise plugin for [XSpec](https://github.com/xspec/xspec) - the unit test and behaviour driven development framework for XSLT, XQuery, and Schematron.

## Features

- 🚀 **Easy installation** - Install any XSpec version with `mise install xspec@3.3.2`
- 🔄 **Automatic dependency management** - Downloads Saxon HE and XMLResolver dependencies automatically
- 🌍 **Environment configuration** - Sets up XSPEC_HOME, SAXON_CP, and PATH variables
- ✅ **Integration testing** - Comprehensive test suite ensures everything works
- 📦 **Version management** - Lists all available XSpec versions from GitHub releases

## Quick Start

### Installation

```bash
# Install the plugin
mise plugin install xspec https://github.com/kludge-works/mise-xspec.git

# Install XSpec (latest version)
mise install xspec@latest

# Or install a specific version
mise install xspec@3.3.2

# Set as global version
mise use -g xspec@3.3.2
```

### Usage

```bash
# Run XSpec tests
xspec.sh my-test.xspec

# Get help
xspec.sh -h

# Test an XQuery module
xspec.sh -q my-xquery-test.xspec

# Test a Schematron schema  
xspec.sh -s my-schematron-test.xspec

# Output test coverage report (XSLT only)
xspec.sh -c my-test.xspec

# Output JUnit report
xspec.sh -j my-test.xspec
```

## Environment Variables

This plugin automatically configures the following environment variables:

- `XSPEC_HOME` - Points to the XSpec installation directory
- `SAXON_CP` - Classpath including Saxon HE and XMLResolver JARs
- `SAXON_HOME` - Points to the Saxon dependency directory
- `PATH` - Includes XSpec's bin directory for direct script execution

## Dependencies

### Automatic Dependencies
- **Saxon HE** - XSLT/XQuery processor (downloaded automatically)
- **XMLResolver** - XML catalog resolver for Saxon 12+ (downloaded automatically)

### Manual Dependencies
- **Java** - Required to run Saxon. Install with `mise use java@latest` if not present

## Example XSpec Test

Create a simple XSLT stylesheet (`greeting.xsl`):
```xml
<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:template match="greeting">
        <result><xsl:value-of select="."/></result>
    </xsl:template>
</xsl:stylesheet>
```

Create an XSpec test (`greeting-test.xspec`):
```xml
<?xml version="1.0" encoding="UTF-8"?>
<x:description xmlns:x="http://www.jenitennison.com/xslt/xspec"
               stylesheet="greeting.xsl">
    <x:scenario label="When processing a greeting">
        <x:context>
            <greeting>Hello World</greeting>
        </x:context>
        <x:expect label="it should return the greeting in result element">
            <result>Hello World</result>
        </x:expect>
    </x:scenario>
</x:description>
```

Run the test:
```bash
xspec.sh greeting-test.xspec
```

## Available Versions

This plugin supports all XSpec versions available on GitHub releases, including:

- **Latest**: 3.3.2 (recommended)
- **Previous versions**: 3.3.1, 3.3.0, 3.2.0, 3.1.4, 3.1.3, etc.
- **Legacy versions**: 2.x series and older

List all available versions:
```bash
mise ls-remote xspec
```

## Compatibility

| XSpec Version | Saxon Version | XMLResolver | Java |
|---------------|---------------|-------------|------|
| 3.x           | Saxon HE 12.9 | 5.2.2       | 8+   |
| 2.x           | Saxon HE 9.9  | -           | 8+   |

## Development

### Local Testing

1. Clone this repository:
```bash
git clone https://github.com/kludge-works/mise-xspec.git
cd mise-xspec
```

2. Link the plugin for development:
```bash
mise plugin link --force xspec .
```

3. Run the test suite:
```bash
mise run test
```

4. Run linting:
```bash
mise run lint
```

### Code Quality

This plugin uses [hk](https://hk.jdx.dev) for modern linting and pre-commit hooks:

- **Automatic formatting**: `stylua` formats Lua code
- **Static analysis**: `luacheck` catches Lua issues  
- **GitHub Actions linting**: `actionlint` validates workflows
- **Pre-commit hooks**: Runs all checks automatically on git commit

### Debugging

Enable debug output to troubleshoot issues:
```bash
MISE_DEBUG=1 mise install xspec@3.3.2
```

## Architecture

### Plugin Files

- `metadata.lua` – Plugin metadata (name, description, version)
- `hooks/available.lua` – Fetches available XSpec versions from GitHub releases API
- `hooks/pre_install.lua` – Provides download URLs for XSpec archives
- `hooks/post_install.lua` – Downloads Saxon HE and XMLResolver dependencies
- `hooks/env_keys.lua` – Configures environment variables (XSPEC_HOME, SAXON_CP, etc.)
- `mise-tasks/test` – Integration test suite

### Dependency Management

The plugin automatically manages XSpec's Java dependencies:

1. **Saxon HE** - Downloads the appropriate Saxon version for the XSpec version
2. **XMLResolver** - Downloads XMLResolver 5.2.2 for Saxon 12+ compatibility
3. **Classpath Configuration** - Sets up `SAXON_CP` with both JAR files

## Troubleshooting

### Java Not Found
```bash
# Install Java using mise
mise use java@latest

# Or check if Java is available
java -version
```

### Permission Issues
```bash
# Ensure XSpec scripts are executable
chmod +x ~/.local/share/mise/installs/xspec/*/bin/xspec.sh
```

### Saxon Classpath Issues
The plugin automatically configures the Saxon classpath. If you encounter issues:
```bash
# Check environment variables
mise env | grep SAXON

# Should show both Saxon and XMLResolver JARs
echo $SAXON_CP
```

## Contributing

1. Fork this repository
2. Create a feature branch: `git checkout -b feature/improvement`
3. Make your changes and add tests
4. Run the test suite: `mise run test`
5. Submit a pull request

## Related Tools

- [XSpec](https://github.com/xspec/xspec) - The XSpec testing framework
- [Saxon](https://www.saxonica.com/html/welcome/welcome.html) - XSLT/XQuery processor
- [mise](https://mise.jdx.dev/) - Development environment manager

## License

MIT
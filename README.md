# mise-xspec

A mise plugin for [XSpec](https://github.com/xspec/xspec) - the unit test and behaviour driven development framework for XSLT, XQuery, and Schematron.

## Quick Start

### Installation

```bash
# Install the plugin
mise plugin install xspec https://github.com/kludgeworks/mise-xspec.git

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

## Development

### Local Testing

1. Clone this repository:
```bash
git clone https://github.com/kludgeworks/mise-xspec.git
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

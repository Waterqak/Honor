# Introduction

This document introduces the project structure, development workflow, required tools, and coding standards used throughout the codebase.
Its purpose is to help developers set up the environment correctly and follow the project's conventions.

## Tools

The project uses the following tools during development:

* [Rojo](https://rojo.space/docs/v7/)
  Used to sync the filesystem with Roblox Studio.

* [Blink](https://1axen.github.io/blink/) (0.18.8)
  Used for networking and remote communication.

* [Pesde](https://pesde.dev/)
  Used as the project's package manager and dependency system.

## Installation

Recommended tools for installing and managing dependencies:

* [Rokit](https://github.com/rojo-rbx/rokit)
  Recommended for managing Roblox development tools.

* [Mise](https://mise.jdx.dev/)
  Recommended but more advanced. Useful for managing runtimes and tool versions.

## Strict Typing

This project requires strict typing in all Luau scripts using:

```lua 
--!strict
```

Strict typing improves reliability, readability, and maintainability.

Read more about Luau type checking here:
[Luau Type Checking](https://create.roblox.com/docs/luau/type-checking)

## Style Guide

The project follows strict naming and formatting conventions.

### Naming Conventions

#### PascalCase

Used for:

* Modules
* Classes
* Types
* Components
* Services

Example:

```lua "
local InventoryService = {}
type PlayerData = {}
```

#### camelCase

Used for:

* Variables
* Parameters
* Table fields

Example:

```lua "
local playerData = {}
local currentSlot = 1
```

#### snake_case

Used for:

* Local functions
* Internal helper methods

Example:

```lua "
local function calculate_damage()
end
```

### General Rules


* Avoid vague variable names.
* Prefer readability over clever abstractions.
* Keep functions focused and predictable.
* Avoid unnecessary nesting when possible.
* Write code assuming another developer will debug it later.

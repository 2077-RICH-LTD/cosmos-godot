# Strategy System Documentation for Designers

## Table of Contents
1. [Overview](#overview)
2. [Core Concepts](#core-concepts)
3. [Getting Started](#getting-started)
4. [Step-by-Step Guide](#step-by-step-guide)
5. [Strategy Types](#strategy-types)
6. [Practical Examples](#practical-examples)
7. [Tips & Best Practices](#tips--best-practices)
8. [Troubleshooting](#troubleshooting)

---

## Overview

The Strategy System is a **data-driven tool** that lets you define how the game processes resources without writing code. Instead of hardcoding game logic, you create configuration files (`.tres`) that describe what should happen to resources.

**Think of it like a recipe book:**
- Each strategy is a recipe
- Each configuration file is a collection of recipes
- When the game needs to process a resource, it follows the recipes you've defined

### What You Can Do

✅ Define how resources are collected  
✅ Convert resources from one type to another  
✅ Merge resources with nearby resources  
✅ Control the order strategies execute  
✅ Enable/disable strategies without code changes  
✅ Create different strategy sets for different game modes  

---

## Core Concepts

### 1. **What is a Strategy?**

A strategy is a **rule** that tells the game what to do with a resource. There are three types:

- **Collect** - Gather resources and multiply them
- **Transform** - Convert one resource type into another
- **Merge** - Combine resources with neighbors

### 2. **What is a Configuration?**

A configuration (`StrategyConfig`) is a **single strategy definition** with these properties:

| Property | What It Does | Example |
|----------|-------------|---------|
| **Type** | Which kind of strategy | "collect", "transform", "merge" |
| **ID** | Unique name for tracking | "collect_water" |
| **Priority** | Execution order (higher = first) | 10 |
| **Enabled** | Turn on/off | true/false |
| **Dependencies** | Wait for other strategies first | ["collect_water"] |
| **Parameters** | Strategy-specific settings | Rules for collecting |

### 3. **What is a Configuration Resource (.tres)?**

A `.tres` file is a **saved collection of strategies** stored in Godot's native format. Think of it as:
- **File format:** `.tres` (Godot Resource)
- **What it contains:** An array of strategy configurations
- **Where it's saved:** Usually in `res://assets/data/strategies/`

### 4. **What is the Strategy Manager?**

The Strategy Manager is the **engine** that:
1. Reads your `.tres` configuration file
2. Creates actual strategy objects from the data
3. Executes them in the correct order
4. Applies the results to resources

You don't need to understand how it works internally - just know it takes your data and makes it happen.

---

## Getting Started

### Prerequisite: Understand Resource Types

The game has 6 resource types defined in `ResourceType.gd`:

| ID | Name | Used For |
|----|------|----------|
| 0 | NONE | Empty/invalid |
| 1 | WATER | Farming resources |
| 2 | WOOD | Natural resources |
| 3 | OIL | Energy resources |
| 4 | FIRE | Combat resources |
| 5 | COSMIC | Special resources |

**This is important:** When creating strategies, you'll refer to resources by these type IDs.

---

## Step-by-Step Guide

### Step 1: Create a Strategy Configuration Resource

**In Godot Editor:**

1. Right-click in the **FileSystem** panel (bottom left)
2. Select **New Resource**
3. Search for **StrategyConfigResource**
4. Click the search result
5. Click **Create** (bottom right dialog)
6. Save the file:
   - Folder: `res://assets/data/strategies/` (create if doesn't exist)
   - Name: Something descriptive like `farm_strategies.tres`
   - Click **Save**

**Result:** You now have a `.tres` file with an empty `strategies` array.

### Step 2: Add Your First Strategy

**In the Inspector (right panel):**

1. Make sure your `.tres` file is selected
2. Expand the **Strategies** section
3. Click the **+** button to add a new strategy
4. A new item `[0]` appears - click it to expand

**You should see these fields:**
```
Type:         "collect"
ID:           "" (empty)
Priority:     0
Enabled:      ☑ (checked)
Dependencies: [] (empty array)
Parameters:   {} (empty)
```

### Step 3: Configure Your First Strategy

**Example: Creating a "Collect Water" Strategy**

1. **Type** → Keep as `"collect"` (or change to the strategy type you want)
2. **ID** → Type `collect_water` (unique name for this strategy)
3. **Priority** → Set to `10` (higher priority = executes first)
4. **Enabled** → Keep checked ✓
5. **Dependencies** → Leave empty (no other strategies needed first)
6. **Parameters** → Expand it

### Step 4: Configure Parameters

Different strategy types have different parameters. Here's what to fill in for each:

#### For "collect" Type:

```
Parameters:
  rules: (Click the + to add)
    [0]:
      type: 1 (WATER)
      allowed: true ✓
      multiplier: 1.0
      consume: true ✓
```

**What this means:**
- **type: 1** → Affect WATER resources
- **allowed: true** → Can be collected
- **multiplier: 1.0** → Keep original amount
- **consume: true** → Remove from source after collecting

#### For "transform" Type:

```
Parameters:
  rules: (Click the + to add)
    [0]:
      from_type: 1 (WATER)
      to_type: 3 (OIL)
      ratio: 0.5
```

**What this means:**
- **from_type: 1** → Take WATER
- **to_type: 3** → Convert to OIL
- **ratio: 0.5** → 1 WATER = 0.5 OIL (50% conversion)

#### For "merge" Type:

```
Parameters:
  rules: (Click the + to add)
    [0]:
      from_type: 1 (WATER)
      neighbor_type: 2 (WOOD)
      radius: 2
      effect_name: "default"
```

**What this means:**
- **from_type: 1** → Primary resource is WATER
- **neighbor_type: 2** → Look for neighboring WOOD
- **radius: 2** → Search up to 2 tiles away
- **effect_name** → Leave as "default" (advanced setting)

### Step 5: Save Your Changes

**Press Ctrl+S** or go to **File → Save** to save the `.tres` file.

---

## Strategy Types

### 1. Collect Strategy

**Purpose:** Gather and multiply resources

**Use When:** You want to harvest resources from a location

**Parameters:**
- `type` - Which resource type to collect
- `allowed` - Can this resource be collected? (true/false)
- `multiplier` - How much to give (1.0 = normal, 0.5 = half, 2.0 = double)
- `consume` - Remove after collecting? (true/false)

**Example:**
```
Collect 1.5x Wood without consuming it
- type: 2 (WOOD)
- allowed: true
- multiplier: 1.5
- consume: false
```

**Game Effect:**
- Player gets 1.5 WOOD
- Original WOOD on map stays

---

### 2. Transform Strategy

**Purpose:** Convert one resource type to another

**Use When:** You want resources to change form (cooking, crafting, conversion)

**Parameters:**
- `from_type` - Starting resource type
- `to_type` - Ending resource type
- `ratio` - Conversion rate

**Example:**
```
Convert 1 WATER into 0.3 FIRE
- from_type: 1 (WATER)
- to_type: 4 (FIRE)
- ratio: 0.3
```

**Game Effect:**
- WATER becomes FIRE
- Amount is reduced to 30%

---

### 3. Merge Strategy

**Purpose:** Combine resources with neighboring resources

**Use When:** Resources interact with nearby tiles

**Parameters:**
- `from_type` - Main resource type
- `neighbor_type` - Nearby resource type to interact with
- `radius` - How far to search
- `effect_name` - How to combine (keep as "default")

**Example:**
```
WOOD merges with nearby WATER within 2 tiles
- from_type: 2 (WOOD)
- neighbor_type: 1 (WATER)
- radius: 2
- effect_name: "default"
```

**Game Effect:**
- Game looks for WATER within 2 tiles of WOOD
- If found, triggers a merge effect

---

## Practical Examples

### Example 1: Farm Resource Collection

**Goal:** Create a farming strategy that collects crops

**File:** Create `farm_strategies.tres`

**Strategy 1 - Collect Crops:**
```
Type:       "collect"
ID:         "collect_crops"
Priority:   10
Enabled:    ✓
Parameters:
  rules:
    [0]: {type: 2, allowed: true, multiplier: 1.0, consume: true}
```

**Result:** Player can collect WOOD (representing crops) from the farm

---

### Example 2: Resource Processing Pipeline

**Goal:** Collect resources → Transform them → Merge with bonuses

**File:** Create `processing_strategies.tres`

**Strategy 1 - Initial Collection:**
```
Type:       "collect"
ID:         "collect_raw"
Priority:   10
Enabled:    ✓
Parameters:
  rules:
    [0]: {type: 1, allowed: true, multiplier: 1.0, consume: true}
```

**Strategy 2 - Process Raw Materials (depends on collection):**
```
Type:       "transform"
ID:         "process_to_oil"
Priority:   5
Enabled:    ✓
Dependencies: ["collect_raw"]
Parameters:
  rules:
    [0]: {from_type: 1, to_type: 3, ratio: 0.8}
```

**Strategy 3 - Bonus from neighbors (depends on processing):**
```
Type:       "merge"
ID:         "merge_bonus"
Priority:   8
Enabled:    ✓
Dependencies: ["process_to_oil"]
Parameters:
  rules:
    [0]: {from_type: 3, neighbor_type: 5, radius: 1, effect_name: "default"}
```

**Execution Flow:**
1. Collect raw materials (priority 10) → executes first
2. Merge bonus (priority 8) → can run after collection
3. Process materials (priority 5) → depends on collection, runs last

---

### Example 3: Multiple Resource Types

**Goal:** Handle different resources differently

**File:** Create `multi_resource_strategies.tres`

**Strategy - Collect Multiple Types:**
```
Type:       "collect"
ID:         "collect_mixed"
Priority:   10
Enabled:    ✓
Parameters:
  rules:
    [0]: {type: 1, allowed: true, multiplier: 1.0, consume: true}
    [1]: {type: 2, allowed: true, multiplier: 1.5, consume: true}
    [2]: {type: 5, allowed: true, multiplier: 0.5, consume: false}
```

**Result:**
- WATER: 1x, consumed
- WOOD: 1.5x, consumed (bonus multiplier!)
- COSMIC: 0.5x, NOT consumed (kept on map)

---

## Tips & Best Practices

### DO ✅

**Use Descriptive IDs**
```
Good:   "collect_water_farm", "transform_oil_power"
Bad:    "s1", "collect1", "t1"
```

**Strategy naming helps with debugging and remembering what each does!**

---

**Group Related Strategies Together**
```
One file for:  "farm_strategies.tres"
Another for:   "battle_strategies.tres"
Third for:     "event_strategies.tres"
```

**This makes it easy to switch between game modes or special events.**

---

**Use Priority Wisely**
```
Priority 10 → Basics (collection, setup)
Priority 5  → Processing (transformation)
Priority 1  → Finalization (merging, bonuses)
```

**Higher priority = executes first. Organize from basic to complex.**

---

**Leverage Dependencies**
```
Strategy A: "collect_water"
Strategy B: "transform_water" with dependency ["collect_water"]
```

**This ensures B only runs after A completes, preventing logic errors.**

---

**Test One Strategy at a Time**
```
Create multiply: 1.0 first
Change to 1.5 to test
Fine-tune the exact number
```

**Small changes during testing help you find the perfect balance.**

---

### DON'T ❌

**Don't Create Circular Dependencies**
```
Bad:  A depends on B, and B depends on A
```

**The game will get stuck in a loop!**

---

**Don't Forget to Save**
```
After every change → Ctrl+S
```

**Unsaved changes won't be loaded into the game.**

---

**Don't Use Consume = false for Everything**
```
Bad:   Multiple strategies with consume: false
Good:  Mix of true and false based on game design
```

**Resources won't disappear and accumulate infinitely!**

---

**Don't Ignore Priority Numbers**
```
Bad:   All set to Priority 0
Good:  Ordered from 10, 5, 1
```

**Random execution order causes unpredictable behavior.**

---

## Troubleshooting

### Problem: Strategies Not Working

**Solution Checklist:**

1. **Is the file saved?**
   - Ctrl+S to save
   - Check the file name doesn't have "*" (unsaved indicator)

2. **Are strategies enabled?**
   - Check the "Enabled" checkbox is ✓
   - Look for "enabled: true" in code

3. **Do resource types match?**
   - Use correct type IDs (1-5)
   - Reference sheet at top of this document

4. **Is the ID unique?**
   - Each strategy needs a different ID
   - Duplicates cause errors

---

### Problem: Wrong Execution Order

**Solution:**

1. Check **Priority** values
   - Higher = executes first
   - Lower = executes later

2. Check **Dependencies**
   - Strategy B won't run until A completes
   - Make sure the dependency ID matches exactly

3. Verify Parameters
   - Wrong parameters cause skipped strategies

---

### Problem: Resources Not Appearing/Disappearing

**Solution:**

1. **Not appearing?**
   - Check `consume: false` for that resource
   - Check `multiplier` isn't 0
   - Verify `allowed: true`

2. **Disappearing?**
   - Check `consume: true` (this removes it)
   - Check `multiplier` value (0.5 removes half)

---

### Problem: Can't Find the .tres File

**Solution:**

1. In Godot, go to **FileSystem** panel
2. Navigate to `res://assets/data/strategies/`
3. If folder doesn't exist:
   - Right-click `res://assets/data/`
   - New Folder
   - Name it `strategies`
   - Your file should be there

---

## Quick Reference Table

### All Resource Types

| Type ID | Name | Common Use |
|---------|------|------------|
| 1 | WATER | Farming, basic resources |
| 2 | WOOD | Materials, natural resources |
| 3 | OIL | Energy, fuel |
| 4 | FIRE | Combat, power |
| 5 | COSMIC | Special, rare |

### Strategy Type Comparison

| Feature | Collect | Transform | Merge |
|---------|---------|-----------|-------|
| **Gather resources?** | ✓ | ✗ | ✗ |
| **Change type?** | ✗ | ✓ | ✗ |
| **Multiply amount?** | ✓ | ✓ (with ratio) | ✗ |
| **Use neighbors?** | ✗ | ✗ | ✓ |
| **Needs Dependencies?** | ✗ (optional) | ✓ (usually) | ✓ (usually) |

### Common Priority Patterns

```
Collect strategies:     Priority 10
Merge strategies:       Priority 8-9
Transform strategies:   Priority 5-6
Special effects:        Priority 1-2
```

---

## Summary

**You've now learned:**
- ✓ What the strategy system is
- ✓ How to create configuration files
- ✓ How to set up strategies
- ✓ When to use each strategy type
- ✓ How to handle multiple resources
- ✓ Best practices for organization
- ✓ How to troubleshoot problems

**Next Steps:**
1. Create your first `strategies.tres` file
2. Add a collect strategy
3. Test it in the game
4. Adjust parameters until it feels right
5. Create more strategies as needed

**Remember:** The system is flexible! Experiment with different values to find what works best for your game.

---

## Questions?

If something isn't working:
1. Check this document for the specific issue
2. Verify all resource type IDs are correct (1-5)
3. Make sure strategy IDs are unique
4. Confirm files are saved
5. Check that enabled = true for strategies you want to use

Happy configuring! 🎮

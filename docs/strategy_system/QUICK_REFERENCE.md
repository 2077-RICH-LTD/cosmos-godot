# Strategy System - Quick Reference

## Essential Information at a Glance

### 5-Minute Quick Start

1. **Create a new resource**: Right-click FileSystem → New Resource → StrategyConfigResource
2. **Save it**: `res://assets/data/strategies/my_strategies.tres`
3. **Add a strategy**: Click + expand Strategies array
4. **Fill in basics**:
   - Type: "collect"
   - ID: "my_collect"
   - Priority: 10
5. **Save**: Ctrl+S
6. **Done!** Ready to use in the game

---

## Resource Type IDs (Memorize These!)

```
1 = WATER
2 = WOOD
3 = OIL
4 = FIRE
5 = COSMIC
```

---

## Strategy Configurations by Type

### COLLECT Strategy

**When to use:** Gathering, harvesting, collection

**Minimal config:**
```
Type: "collect"
ID: "my_collect"
Priority: 10
Parameters:
  rules:
    [0]: {type: 1, allowed: true, multiplier: 1.0, consume: true}
```

**Parameters explained:**
- `type` - Resource type ID (1-5)
- `allowed` - Can collect? (true/false)
- `multiplier` - Amount to give (1.0 = normal, 2.0 = double)
- `consume` - Remove from source? (true/false)

---

### TRANSFORM Strategy

**When to use:** Convert one resource to another

**Minimal config:**
```
Type: "transform"
ID: "my_transform"
Priority: 5
Dependencies: ["my_collect"]
Parameters:
  rules:
    [0]: {from_type: 1, to_type: 3, ratio: 0.5}
```

**Parameters explained:**
- `from_type` - Starting resource type ID (1-5)
- `to_type` - Ending resource type ID (1-5)
- `ratio` - Conversion (0.5 = half amount, 2.0 = double)

---

### MERGE Strategy

**When to use:** Combine with neighboring resources

**Minimal config:**
```
Type: "merge"
ID: "my_merge"
Priority: 8
Parameters:
  rules:
    [0]: {from_type: 1, neighbor_type: 2, radius: 2, effect_name: "default"}
```

**Parameters explained:**
- `from_type` - Main resource type ID (1-5)
- `neighbor_type` - Neighbor resource type ID (1-5)
- `radius` - Search distance (1-10)
- `effect_name` - Always "default"

---

## Common Patterns

### Pattern 1: Simple Harvesting
```
Collect WATER at 1x amount, consumed
Type: collect, Parameters: {type: 1, allowed: true, multiplier: 1.0, consume: true}
```

### Pattern 2: Multiplied Harvesting
```
Collect WOOD at 2x amount, consumed
Type: collect, Parameters: {type: 2, allowed: true, multiplier: 2.0, consume: true}
```

### Pattern 3: Non-Destructive Collection
```
Collect COSMIC at 0.5x amount, NOT consumed
Type: collect, Parameters: {type: 5, allowed: true, multiplier: 0.5, consume: false}
```

### Pattern 4: Simple Conversion
```
Convert WATER to OIL at 50% ratio
Type: transform, Parameters: {from_type: 1, to_type: 3, ratio: 0.5}
```

### Pattern 5: Chained Processing
```
Strategy A: Collect (Priority 10)
Strategy B: Transform (Priority 5, depends on A)
Strategy C: Merge (Priority 8, depends on A)
Dependencies: B depends on ["A_id"], C depends on ["A_id"]
```

---

## Field Legend

| Field | Type | Example | Notes |
|-------|------|---------|-------|
| Type | String | "collect" | Must be: collect, merge, or transform |
| ID | String | "collect_water" | Must be unique, no spaces |
| Priority | Number | 10 | Higher = runs first (0-100) |
| Enabled | Bool | true | ☑ checked = enabled |
| Dependencies | Array | ["collect_raw"] | Wait for these IDs first |
| Parameters | Dict | {} | Different per type |

---

## Priority Ordering

**Suggested Pattern:**

```
Initial Setup:    Priority 10
Secondary:        Priority 8-9
Processing:       Priority 5-6
Finalization:     Priority 1-3
```

**Remember:** Higher number = executes FIRST

---

## When to Use Each Strategy Type

| Task | Strategy Type |
|------|---------------|
| Get a resource | Collect |
| Change resource type | Transform |
| Combine with neighbors | Merge |
| Do mulitple things | Use multiple strategies |
| Multi-step process | Chain with dependencies |

---

## Do's and Don'ts Quick

### ✅ DO
- Use descriptive IDs: `collect_water_farm`
- Organize by file: `farm_strategies.tres`, `battle_strategies.tres`
- Use priority order: 10, 8, 5, 1
- Set up dependencies
- Save with Ctrl+S
- Test multipliers: 1.0 → 1.5 → 2.0
- Use consume wisely

### ❌ DON'T
- Use confusing IDs: `s1`, `thing123`
- Mix everything in one file
- All strategies at priority 0
- Forget dependencies
- Leave files unsaved
- Jump to complex multipliers
- Use consume = false everywhere

---

## Troubleshooting Checklist

| Problem | Check This |
|---------|-----------|
| Not working | Is enabled ✓ checked? |
| Wrong order | Are priorities set correctly? |
| Ignoring dependencies | Do IDs match exactly? |
| Resource type wrong | Resource IDs 1-5? |
| File not loading | Is it saved? |
| Infinite resources | Set consume = true |
| Resources disappearing | Check multiplier ≠ 0 |
| Duplicate IDs | Each ID must be unique |

---

## Example: Complete Farm Setup

**File: `farm_strategies.tres`**

```
Strategies:
  [0]:
    Type: "collect"
    ID: "farm_collect"
    Priority: 10
    Enabled: ✓
    Dependencies: []
    Parameters:
      rules:
        [0]: {type: 1, allowed: true, multiplier: 1.0, consume: true}
        [1]: {type: 2, allowed: true, multiplier: 1.2, consume: true}

  [1]:
    Type: "transform"
    ID: "farm_process"
    Priority: 5
    Enabled: ✓
    Dependencies: ["farm_collect"]
    Parameters:
      rules:
        [0]: {from_type: 1, to_type: 3, ratio: 0.8}
```

**Result:** Collects WATER (1x) and WOOD (1.2x), then transforms WATER to OIL (80%)

---

## Common Mistakes Explained

### Mistake 1: Mixed-Up Dependencies
```
❌ Strategy "transform_oil" needs "collect_water" to run first
   But you don't list it in Dependencies
❌ Dependencies: []

✅ Dependencies: ["collect_water"]
```

### Mistake 2: Wrong Resource Type
```
❌ Parameters: {type: 10}  ← No type 10!
✓ Parameters: {type: 1}   ← Use 1-5 only
```

### Mistake 3: Forgotten Save
```
❌ Made changes, game doesn't show them
✓ Press Ctrl+S after every change
```

### Mistake 4: Duplicate IDs
```
❌ Two strategies both named "collect"
✓ Name them "collect_water" and "collect_wood"
```

---

## Pro Tips

**Tip 1: Test in Stages**
```
Start: multiplier: 1.0
Test, then: multiplier: 1.5
Test, then: multiplier: 2.0
```

**Tip 2: Use Dependencies Strategically**
```
Makes sure collection happens before transformation
Prevents logic errors and unpredictable behavior
```

**Tip 3: Keep Files Organized**
```
farm_strategies.tres
battle_strategies.tres
event_strategies.tres
↑ Easy to maintain and update
```

**Tip 4: Document Your Choices**
```
Why did you choose multiplier 1.5?
Write it down or comment in the game code
```

---

## Copy-Paste Templates

### Template 1: Basic Collection
```
Type: "collect"
ID: "???"
Priority: 10
Enabled: ✓
Parameters:
  rules:
    [0]: {type: ???, allowed: true, multiplier: 1.0, consume: true}
```

### Template 2: Conversion Pipeline
```
[A] Type: "collect", ID: "get_raw", Priority: 10
[B] Type: "transform", ID: "process_raw", Priority: 5, Dependencies: ["get_raw"]
[C] Type: "merge", ID: "combine", Priority: 8, Dependencies: ["process_raw"]
```

### Template 3: Multi-Resource Collection
```
Type: "collect"
ID: "harvest_all"
Priority: 10
Parameters:
  rules:
    [0]: {type: 1, allowed: true, multiplier: 1.0, consume: true}
    [1]: {type: 2, allowed: true, multiplier: 1.5, consume: true}
    [2]: {type: 5, allowed: true, multiplier: 0.5, consume: false}
```

---

## Saving Your Work

After every change:
```
Press: Ctrl + S
Look for: Green checkmark (no *)
```

If you see `filename.tres*` with an asterisk, it's not saved!

---

## When Things Break

1. **Restart Godot** - Sometimes clears caches
2. **Reload the .tres file** - Close and reopen
3. **Check console** - Look for error messages
4. **Verify all type IDs** - Use 1-5 only
5. **Check game code** - Make sure it's using the right file

---

## Where to Put Files

```
res/
  ├── assets/
  │   └── data/
  │       └── strategies/  ← PUT YOUR .tres FILES HERE
  │           ├── farm_strategies.tres
  │           ├── battle_strategies.tres
  │           └── event_strategies.tres
```

Create the folders if they don't exist!

---

## Need More Help?

See the full documentation: `DESIGNER_GUIDE.md`

Quick answers in this file: Look above ⬆️

Still confused? Ask a programmer to help set up the first strategy, then copy the pattern!

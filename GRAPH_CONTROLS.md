# Graph Controls and Display Guide

## Keeping Graphs Open ✅

**Good news:** All graphs now stay open until YOU close them!

### How It Works

When you run a simulation:
```octave
>> frc_simulation
```

1. Simulation runs (~45 seconds)
2. **4 figure windows appear**
3. Script pauses with message: "Press ENTER to return to Octave prompt..."
4. **Graphs stay visible** - explore them while paused!
5. Press ENTER when ready to return to command line
6. **Graphs remain open** even after script finishes

---

## Interactive Controls

### Zoom and Pan

**Zoom In/Out:**
- Mouse wheel: Scroll to zoom
- Toolbar: Click magnifying glass icon
- Keyboard: + / - keys

**Pan/Move:**
- Toolbar: Click hand icon to enable pan mode
- Click and drag to move around

**Reset View:**
- Toolbar: Click "home" icon
- Or double-click the plot

### 3D Plot Controls (Figure 2)

**Rotate:**
- Click and drag directly on 3D plot
- Changes viewing angle in real-time

**Zoom:**
- Mouse wheel while hovering over 3D plot

**Elevation/Azimuth:**
- View → Camera toolbar for precise control

### Saving Figures

**Method 1: File Menu**
```
File → Save As
- PNG (raster, good for presentations)
- PDF (vector, good for papers)
- SVG (vector, editable in Inkscape/Illustrator)
- EPS (vector, for LaTeX)
```

**Method 2: Command Line**
```octave
>> print -dpng 'figure1.png'        % Save current figure as PNG
>> print -dpdf 'results.pdf'        % Save as PDF
>> print -dsvg 'plot.svg'           % Save as SVG
```

**Method 3: Copy to Clipboard**
```
Edit → Copy Figure
```
Then paste into PowerPoint, Word, etc.

---

## Managing Multiple Windows

### When 4 Figures Appear

After `frc_simulation` runs, you'll have:
1. **Figure 1:** FRC Fusion Dynamics (9 subplots)
2. **Figure 2:** 3D FRC Geometry (4 snapshots)
3. **Figure 3:** Parameter Space Exploration
4. **Figure 4:** Phase Space Diagrams

**Tip:** Arrange them on your screen:
- Drag title bars to move windows
- Click figure to bring to front
- Minimize ones you're not viewing

### Closing Figures

**Close one figure:**
- Click X button on that window
- Or: `>> close(1)` (closes Figure 1)

**Close all figures:**
```octave
>> close all
```

**Close all except Figure 1:**
```octave
>> close([2 3 4])
```

---

## Workflow Examples

### Example 1: Quick View

```octave
>> frc_simulation
[simulation runs, graphs appear]
Press ENTER to return to Octave prompt...
[Press ENTER immediately]
>>
```
Graphs stay open in background while you work!

### Example 2: Detailed Exploration

```octave
>> frc_simulation
[simulation runs, graphs appear]
Press ENTER to return to Octave prompt...
[DON'T press ENTER yet - explore graphs:]
  - Zoom into fusion power peak
  - Rotate 3D FRC geometry
  - Read phase space diagrams
[When done exploring, press ENTER]
>>
```

### Example 3: Save and Compare

```octave
>> frc_simulation
[Graphs appear - baseline case]
Press ENTER...
[Press ENTER]

>> % Now modify parameters
>> % Edit frc_simulation.m: B_max = 25.0
>> frc_simulation
[New graphs appear for high-B case]

% Now you have 8 windows open (2 sets of 4)
% Compare baseline vs high-B results side-by-side!
```

---

## Troubleshooting

### Problem: Graphs disappear when script ends

**Solution:** They shouldn't anymore! Update to latest version.

If still happening:
```octave
>> graphics_toolkit('qt')     % Try Qt toolkit
>> frc_simulation
```

Or:
```octave
>> graphics_toolkit('fltk')   % Try FLTK toolkit
>> frc_simulation
```

### Problem: Graphs freeze/unresponsive

**Solution:**
```octave
>> drawnow                    % Force redraw
```

Or close and reopen:
```octave
>> close all
>> frc_simulation
```

### Problem: Want to run script non-interactively

If you DON'T want the pause (e.g., for batch processing):

**Option 1:** Comment out the `input()` line
```matlab
% Edit frc_simulation.m line ~730:
% input('', 's');  % Comment this out
```

**Option 2:** Run with automatic response
```bash
echo "" | octave --eval "frc_simulation"
```

### Problem: Too many windows open

```octave
>> close all                  % Close everything
>> clear all                  % Clear memory
>> frc_simulation            % Fresh start
```

---

## Keyboard Shortcuts (Octave GUI)

| Action | Shortcut |
|--------|----------|
| Zoom in | `+` or `Ctrl+=` |
| Zoom out | `-` or `Ctrl+-` |
| Reset view | `Ctrl+0` |
| Save figure | `Ctrl+S` |
| Copy figure | `Ctrl+C` |
| Close figure | `Ctrl+W` or `Alt+F4` |
| Next figure | `Ctrl+Tab` |

---

## Advanced: Custom Figure Positions

Add this to beginning of simulation scripts to position windows automatically:

```matlab
% At start of frc_simulation.m (after line 10):
set(0, 'DefaultFigurePosition', [100, 100, 1400, 900]);  % Large figures
```

Or position each figure separately:
```matlab
figure('Position', [50, 50, 800, 600]);      % Top-left
figure('Position', [900, 50, 800, 600]);     % Top-right
figure('Position', [50, 700, 800, 600]);     % Bottom-left
figure('Position', [900, 700, 800, 600]);    % Bottom-right
```

---

## Summary

✅ **Graphs stay open automatically** - no special action needed
✅ **Press ENTER to return to command prompt** while graphs remain visible
✅ **Interactive controls** - zoom, pan, rotate, save
✅ **Multiple windows** - compare different runs side-by-side
✅ **Close when you want** - click X or use `close all`

**Bottom line:** Run your simulation, explore the graphs at your leisure, and they'll stay open until YOU decide to close them!

🎨📊 **Happy visualizing!**

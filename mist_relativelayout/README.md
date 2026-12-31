# 📐 Mist Layout Tool v1.0

A specialized development utility for creating relative prop-to-prop attachments. Designed by **Mist & Gemini 🦾🤖**.

## 📋 Overview
Unlike standard prop tools that attach items to a player's bones, this tool calculates the exact offset between two world objects (a **Base** and a **Child**). This allows you to "glue" items to furniture so that if the furniture moves, the items follow perfectly.

## 🚀 Workflow
1. **Select Base:** Spawn your anchor object (e.g., a Desk or Counter).
2. **Select Child:** Spawn the item you want to place (e.g., a Laptop or Coffee Maker).
3. **Adjust:** Move and rotate the Child until it sits perfectly on the Base.
4. **Export:** Hit [E] to copy the relative `AttachEntityToEntity` code to your clipboard and F8 console.

## ⌨️ Controls
- **Arrow Keys**: Move Forward/Back/Left/Right.
- **Mouse Scroll**: Adjust Height (Z-Axis).
- **[H]**: Toggle between **Move Mode** and **Rotate Mode**.
- **[Q]**: Toggle **Free-Orbit Camera** (centered on your objects).
- **[LSHIFT]**: Hold for ultra-fine precision adjustments.
- **[E]**: Finish and Export data.
- **[ESC]**: Cancel and cleanup workspace.

## 💻 How to use the Export
The tool will give you a line of code like this:
```lua
AttachEntityToEntity(attachedItem, baseEntity, 0, 0.15, 0.05, 0.82, 0.0, 0.0, 90.0, false, false, false, false, 2, true)
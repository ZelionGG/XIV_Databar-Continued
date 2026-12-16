# XIV_Databar Continued

## [5.11](https://github.com/ZelionGG/XIV_Databar-Continued/releases/tag/5.11) (2026-12-17)

[Full Changelog](https://github.com/ZelionGG/XIV_Databar-Continued/compare/5.10.1...5.11) [Previous Releases](https://github.com/ZelionGG/XIV_Databar-Continued/releases)

> **Version 5.11**
>
> This update moves the XP bar out of **Currency** into its own **Experience** module, so it stays available on Classic Era, TBC, and Forever. Profiles that had **Currency** enabled and the XP bar option left on keep the bar.
> It also fixes item use after a click on **Gold**, the hearth cooldown on **Travel** when the default stone is not in your bags, the **Travel** tooltip anchor, and a Classic **Micromenu** refresh that could show or hide Blizzard buttons.

### _Global :_

- 🆕 _**NEW** -_ The XP bar, its class color, and its tooltip are now the **Experience** module. **Currency** no longer shows experience. Existing profiles keep the bar when **Currency** was enabled and the XP bar option was left on.
- 🐞 _**BUGFIX** -_ Clicking **Gold** uses the backpack button. A later right-click can use an item in a bag again. The click no longer opens every bag, and an item on the cursor goes into the backpack.
- 🐞 _**BUGFIX** -_ The **Travel** cooldown tooltip anchors on the button under the cursor.

### _Classic :_

- 🐞 _**BUGFIX** -_ The **Travel** tooltip shows the hearth cooldown on Classic Era, TBC, and MoP when the default hearthstone is not in your bags.
- 🐞 _**BUGFIX** -_ The **Micromenu** no longer refreshes Blizzard micro buttons when reading the store or talent lock state.

from pathlib import Path
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch
import matplotlib.pyplot as plt

out_dir = Path(__file__).parent
out_dir.mkdir(parents=True, exist_ok=True)

fig, (ax_top, ax_bot) = plt.subplots(
    2, 1, figsize=(12, 7.5), gridspec_kw={"height_ratios": [1.0, 1.25]}
)
fig.patch.set_facecolor("#041122")

for ax in (ax_top, ax_bot):
    ax.set_facecolor("#041122")
    ax.set_xlim(0, 100)
    ax.set_ylim(0, 100)
    ax.axis("off")


def draw_box(ax, x, y, w, h, title, body, edge_color, fill_color="#0B2240"):
    box = FancyBboxPatch(
        (x, y),
        w,
        h,
        boxstyle="round,pad=1.2,rounding_size=3",
        linewidth=1.8,
        edgecolor=edge_color,
        facecolor=fill_color,
    )
    ax.add_patch(box)
    ax.text(
        x + w / 2,
        y + h * 0.68,
        title,
        ha="center",
        va="center",
        color=edge_color,
        fontsize=11,
        fontweight="bold",
    )
    ax.text(
        x + w / 2,
        y + h * 0.30,
        body,
        ha="center",
        va="center",
        color="#E2E8F0",
        fontsize=9,
    )


# --- الجزء العلوي: حلقة تجربة المستخدم (Impact Loop) ---
ax_top.text(
    50,
    92,
    "Product Experience Loop: From Curiosity to Action",
    ha="center",
    va="center",
    color="white",
    fontsize=13,
    fontweight="bold",
)

draw_box(
    ax_top,
    5,
    22,
    25,
    48,
    "1. Explore",
    "Ocean Layers & Globe\nDepths, species & telemetry",
    "#00D4FF",
)
draw_box(
    ax_top,
    37.5,
    22,
    25,
    48,
    "2. Understand",
    "Conservation & Adopt\nPlastic & climate impact",
    "#FFD60A",
)
draw_box(
    ax_top,
    70,
    22,
    25,
    48,
    "3. Act & Reinforce",
    "Trash Game Mission\nClear water & return to care",
    "#2ECC71",
)

arrow_style = dict(arrowstyle="-|>", mutation_scale=16, lw=2, color="#94A3B8")
ax_top.add_patch(FancyArrowPatch((31.2, 46), (36.3, 46), **arrow_style))
ax_top.add_patch(FancyArrowPatch((63.7, 46), (68.8, 46), **arrow_style))

# سهم عودة يوضح استمرارية الحلقة
loop_arrow = FancyArrowPatch(
    (82.5, 20.5),
    (17.5, 20.5),
    connectionstyle="arc3,rad=-0.22",
    arrowstyle="-|>",
    mutation_scale=14,
    lw=1.5,
    linestyle="--",
    color="#38BDF8",
)
ax_top.add_patch(loop_arrow)
ax_top.text(
    50,
    4,
    "Continuous learning & impact loop",
    ha="center",
    va="center",
    color="#7DD3FC",
    fontsize=8.5,
)

# --- الجزء السفلي: Business Model ---
ax_bot.text(
    50,
    92,
    "Business Model: Educational Value & Sustainable Revenue",
    ha="center",
    va="center",
    color="white",
    fontsize=13,
    fontweight="bold",
)

draw_box(
    ax_bot,
    5,
    20,
    27,
    56,
    "B2B: Schools & STEM",
    "Annual institutional plan\nInteractive science & eco-labs\nClassroom & activity use",
    "#38BDF8",
)
draw_box(
    ax_bot,
    36.5,
    20,
    27,
    56,
    "Freemium: Individuals",
    "Free core exploration & game\nPro pass: deeper layers,\nprogress & extra challenges",
    "#FFD60A",
)
draw_box(
    ax_bot,
    68,
    20,
    27,
    56,
    "CSR & Eco Partners",
    "Sponsored cleanup missions\nMarine awareness campaigns\nSustainability initiatives",
    "#34D399",
)

ax_bot.text(
    50,
    5,
    "Core Value: Turning real marine & climate data into engaging education and measurable awareness",
    ha="center",
    va="center",
    color="#CBD5E1",
    fontsize=9,
)

plt.tight_layout()
diagram_path = out_dir / "product_journey_and_business_model.png"
plt.savefig(diagram_path, dpi=220, bbox_inches="tight", facecolor=fig.get_facecolor())
plt.close()

print(f"Saved diagram to:\n- {diagram_path}")
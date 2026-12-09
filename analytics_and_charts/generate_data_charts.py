from pathlib import Path
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

out_dir = Path(__file__).parent
out_dir.mkdir(parents=True, exist_ok=True)

# 1. جدول بيانات طبقات المحيط والأثر البيئي (عدّلي الأرقام حسب بياناتك)
df_layers = pd.DataFrame({
    "Layer": [
        "Sunlight (0-200m)",
        "Twilight (200-1000m)",
        "Midnight (1000-4000m)",
    ],
    "Species_Count": [3400, 2350, 1295],  # مجموعها 7045 كائن
    "Plastic_Impact_Index": [0.85, 0.55, 0.25],
    "Warming_Sensitivity": [0.90, 0.60, 0.35],
})

print("=== Ocean Layers & Impact Table ===")
print(df_layers.to_string(index=False))

# رسم المقارنة للطبقات والأثر
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13, 5))
fig.patch.set_facecolor("#061A33")

for ax in (ax1, ax2):
    ax.set_facecolor("#0B2545")
    ax.tick_params(colors="white")
    ax.xaxis.label.set_color("white")
    ax.yaxis.label.set_color("white")
    ax.title.set_color("white")
    for spine in ax.spines.values():
        spine.set_edgecolor("#3A608F")

# الرسم الأول: عدد الكائنات حسب الطبقة
bars = ax1.bar(
    df_layers["Layer"],
    df_layers["Species_Count"],
    color=["#00D4FF", "#3B82F6", "#8B5CF6"],
    width=0.52,
)
ax1.set_title("Species Distribution by Ocean Layer", fontsize=13, fontweight="bold")
ax1.set_ylabel("Species Count")
ax1.tick_params(axis="x", rotation=15)
ax1.grid(axis="y", linestyle="--", alpha=0.25, color="white")

for bar in bars:
    h = bar.get_height()
    ax1.text(
        bar.get_x() + bar.get_width() / 2,
        h + 70,
        f"{int(h)}",
        ha="center",
        va="bottom",
        color="white",
        fontweight="bold",
        fontsize=9.5,
    )

# الرسم الثاني: مؤشر أثر التلوث والحرارة
y = np.arange(len(df_layers["Layer"]))
height = 0.35
ax2.barh(
    y + height / 2,
    df_layers["Plastic_Impact_Index"],
    height,
    label="Plastic Impact",
    color="#FF9F1C",
)
ax2.barh(
    y - height / 2,
    df_layers["Warming_Sensitivity"],
    height,
    label="Warming Sensitivity",
    color="#2ECC71",
)
ax2.set_yticks(y)
ax2.set_yticklabels(df_layers["Layer"])
ax2.set_xlim(0, 1.1)
ax2.set_xlabel("Normalized Index (0.0 - 1.0)")
ax2.set_title("Environmental Threat Profile", fontsize=13, fontweight="bold")
ax2.grid(axis="x", linestyle="--", alpha=0.25, color="white")
legend = ax2.legend(facecolor="#061A33", edgecolor="#3A608F", labelcolor="white")

plt.tight_layout()
chart1_path = out_dir / "ocean_layers_and_impact.png"
plt.savefig(chart1_path, dpi=220, bbox_inches="tight", facecolor=fig.get_facecolor())
plt.close()

# 2. جدول ومخطط مبسط لمقاييس الأداء (Telemetry)
df_telemetry = pd.DataFrame({
    "Metric": [
        "Bundled Organisms",
        "Local Read Avg (ms)",
        "WoRMS API Avg (ms)",
        "Cache Hit Avg (ms)",
    ],
    "Value": [7045.0, 46.60, 0.0, 0.0],
})
print("\n=== Telemetry Summary Table ===")
print(df_telemetry.to_string(index=False))

fig2, ax = plt.subplots(figsize=(7.5, 3.8))
fig2.patch.set_facecolor("#061A33")
ax.set_facecolor("#0B2545")
ax.tick_params(colors="white")
ax.title.set_color("white")
for spine in ax.spines.values():
    spine.set_edgecolor("#3A608F")

perf_labels = ["Local Read (ms)", "WoRMS API (ms)", "Cache Hit (ms)"]
perf_values = [46.60, 0.0, 0.0]
perf_bars = ax.bar(perf_labels, perf_values, color="#38BDF8", width=0.45)
ax.set_ylim(0, max(perf_values + [10]) * 1.25)
ax.set_ylabel("Milliseconds (ms)", color="white")
ax.set_title("Data & Telemetry Latency Overview", fontsize=12, fontweight="bold")
ax.grid(axis="y", linestyle="--", alpha=0.25, color="white")

for bar in perf_bars:
    val = bar.get_height()
    ax.text(
        bar.get_x() + bar.get_width() / 2,
        val + 1.2,
        f"{val:.2f} ms",
        ha="center",
        va="bottom",
        color="white",
        fontweight="bold",
    )

plt.tight_layout()
chart2_path = out_dir / "telemetry_overview.png"
plt.savefig(chart2_path, dpi=220, bbox_inches="tight", facecolor=fig2.get_facecolor())
plt.close()

print(f"\nSaved charts to:\n- {chart1_path}\n- {chart2_path}")
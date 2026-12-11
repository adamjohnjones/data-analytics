# HealthStat: Hospital Performance and Benchmarking

**Tools:** Power BI, Power Query

A benchmarking dashboard for elective hip replacement inpatient stays in New York State. It compares hospitals on length of stay (LOS) and cost per discharge, and lets you open a profile for any single hospital. All data preparation was done in Power Query.

![LOS comparison](images/los-comparison.png)

## What it answers
- How long do patients stay, and which hospitals are above or below average?
- What does a discharge cost, and which hospitals are most and least expensive?
- What drives longer stays and higher costs?
- How does one hospital compare with the overall average?

## Pages

| Page | What it shows |
|---|---|
| **LOS comparison** | For a chosen health service area: surgeons, average LOS, hospitals and discharges. Average LOS and total discharges by hospital, the 3 highest and 3 lowest LOS, and a key influencers view of what increases LOS. |
| **Cost comparison** | Average cost per discharge against average LOS for each hospital, the 3 highest and 3 lowest costs, and a key influencers view of what increases cost. |
| **Hospital profile** | Pick a hospital to see its LOS and cost against the overall average, discharges by illness severity and by diagnosis, and risk of mortality by severity. |

![Cost comparison](images/cost-comparison.png)
![Hospital profile](images/hospital-profile.png)

## Things the dashboard shows
For the Capital/Adirondack health service area (15 hospitals, 2,542 discharges, 49 surgeons):
- Average LOS is 2.39 days, but hospitals range from about 1.7 to 3.6 days.
- Average cost per discharge is about $13.87K, and hospitals range from about $8.5K to $28K.
- The key influencers view links longer stays to major risk of mortality and to discharge to a skilled nursing home, and higher costs to extreme illness severity.

## Files
- [Full-page PDF export](../../pdf-exports/hospital-performance-and-benchmarking.pdf)

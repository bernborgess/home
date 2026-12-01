Binary Search Cheatsheet:
```mermaid
graph LR
    %% Styling to distinguish the branches
    classDef question fill:#e1f5fe,stroke:#0288d1,stroke-width:2px;
    classDef exact fill:#e8f5e9,stroke:#388e3c,stroke-width:2px;
    classDef first fill:#fff3e0,stroke:#f57c00,stroke-width:2px;
    classDef last fill:#fce4ec,stroke:#d81b60,stroke-width:2px;

    %% The Decision Tree
    Start([Ask Yourself]) --> Q1{Exact<br>Value?}
    
    Q1 -- Yes --> Exact
    Q1 -- No --> Q2{Boundary<br>Transition?}
    
    Q2 -- "FIRST TRUE<br>(F F T T)" --> FirstTrue
    Q2 -- "LAST TRUE<br>(T T F F)" --> LastTrue

    %% Exact Match Template
    subgraph Exact ["<b>Exact Match Template</b>"]
        direction TB
        E_L["<b>Loop</b><br>while (l &lt;= r)"]
        E_M["<b>Mid</b><br>m = l + (r - l) / 2"]
        E_C["<b>Conditions</b><br>if arr[m] == target return m<br>if arr[m] &lt; target l = m + 1<br>if arr[m] &gt; target r = m - 1"]
        E_R["<b>Return</b><br>-1 (if not found)"]
        
        E_L --> E_M --> E_C --> E_R
    end

    %% First True Template
    subgraph FirstTrue ["<b>First True Template</b><br>(Lower Bound)"]
        direction TB
        F_L["<b>Loop</b><br>while (l &lt; r)"]
        F_M["<b>Mid</b><br>m = l + (r - l) / 2"]
        F_C["<b>Conditions</b><br>if cond(m) is TRUE r = m<br>if cond(m) is FALSE l = m + 1"]
        F_R["<b>Return</b><br>l"]
        
        F_L --> F_M --> F_C --> F_R
    end

    %% Last True Template
    subgraph LastTrue ["<b>Last True Template</b><br>(Upper Bound)"]
        direction TB
        L_L["<b>Loop</b><br>while (l &lt; r)"]
        L_M["<b>Mid</b> ⚠️<br>m = l + (r - l + 1) / 2"]
        L_C["<b>Conditions</b><br>if cond(m) is TRUE l = m<br>if cond(m) is FALSE r = m - 1"]
        L_R["<b>Return</b><br>l"]
        
        L_L --> L_M --> L_C --> L_R
    end

    %% Apply colors
    class Q1,Q2 question;
    class Exact exact;
    class FirstTrue first;
    class LastTrue last;
```

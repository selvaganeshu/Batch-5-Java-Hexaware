Logistics Network and Delivery Windows
1. Binary Search Tree for Hub Codes
A Binary Search Tree (BST) is used to store hub codes and perform insertion, searching, and height calculation.
Sample Hub Codes
HUB50, HUB30, HUB70, HUB20, HUB40, HUB60, HUB80


Insertion Pseudocode
START

CREATE an empty BST

FUNCTION INSERT(root, hubCode)

    IF root is NULL THEN
        CREATE a new node with hubCode
        RETURN the new node
    END IF

    IF hubCode == root.data THEN
        RETURN root
    ELSE IF hubCode < root.data THEN
        root.left = INSERT(root.left, hubCode)
    ELSE
        root.right = INSERT(root.right, hubCode)
    END IF

    RETURN root

END FUNCTION

FOR each hubCode in hubCodes
    root = INSERT(root, hubCode)
END FOR

STOP


Searching Pseudocode
START

FUNCTION SEARCH(root, hubCode)

    IF root is NULL THEN
        PRINT "Hub Code Not Found"
        RETURN FALSE
    END IF

    IF root.data == hubCode THEN
        PRINT "Hub Code Found"
        RETURN TRUE
    ELSE IF hubCode < root.data THEN
        RETURN SEARCH(root.left, hubCode)
    ELSE
        RETURN SEARCH(root.right, hubCode)
    END IF

END FUNCTION

STOP


Height Calculation Pseudocode
START

FUNCTION HEIGHT(root)

    IF root is NULL THEN
        RETURN -1
    END IF

    leftHeight = HEIGHT(root.left)
    rightHeight = HEIGHT(root.right)

    RETURN 1 + MAX(leftHeight, rightHeight)

END FUNCTION

STOP


Dry Run
Inserted Hub Codes:
HUB50, HUB30, HUB70, HUB20, HUB40, HUB60, HUB80

             HUB50
            /     \
        HUB30     HUB70
        /   \     /   \
    HUB20 HUB40 HUB60 HUB80

Left Height = 1
Right Height = 1

Tree Height = 2


Sorted Input Example
Input:
HUB10, HUB20, HUB30, HUB40, HUB50

BST:

HUB10
   \
   HUB20
      \
      HUB30
         \
         HUB40
            \
            HUB50

Tree Height = 4


Sample Output
Hub Codes Inserted Successfully

Searching Hub Code: HUB40
Hub Code Found

Tree Height: 2

For Sorted Input:
Tree Height: 4

Sorted Input Creates an Unbalanced BST.


Time and Space Complexity
Operation	Average Time	Worst-case Time	Space
Insertion	O(log n)	O(n)	O(h)
Searching	O(log n)	O(n)	O(h)
Height Calculation	O(n)	O(n)	O(h)
2. HashMap for Parcel Tracking and Duplicate Scans
A HashMap is used to store parcel tracking numbers and their scanned hub codes. It identifies when the same parcel is scanned more than once at the same hub.
Insertion and Duplicate Detection Pseudocode
START

CREATE an empty HashMap

FUNCTION SCAN_PARCEL(trackingNumber, hubCode)

    IF HashMap contains trackingNumber THEN

        CREATE an existingHubSet for trackingNumber

        IF existingHubSet contains hubCode THEN
            PRINT "Duplicate Scan Detected"
        ELSE
            ADD hubCode to existingHubSet
            PRINT "New Hub Scan Registered"
        END IF

    ELSE

        CREATE an empty Set
        ADD hubCode to Set
        HashMap.put(trackingNumber, Set)

        PRINT "Parcel Scan Registered"

    END IF

END FUNCTION

STOP


Example Input
Tracking Number: TRK101
Hub Code: HUB01

Tracking Number: TRK101
Hub Code: HUB02

Tracking Number: TRK101
Hub Code: HUB01

Tracking Number: TRK102
Hub Code: HUB03


Dry Run
Step 1:
TRK101 → HUB01
Parcel Scan Registered

Step 2:
TRK101 → HUB02
New Hub Scan Registered

Step 3:
TRK101 → HUB01
Duplicate Scan Detected

Step 4:
TRK102 → HUB03
Parcel Scan Registered


Sample Output
TRK101 - HUB01: Parcel Scan Registered
TRK101 - HUB02: New Hub Scan Registered
TRK101 - HUB01: Duplicate Scan Detected
TRK102 - HUB03: Parcel Scan Registered

Total Scans: 4
Duplicate Scans: 1
Unique Tracking Numbers: 2


Time and Space Complexity
Operation	Average Time	Worst-case Time
Insertion	O(1)	O(n)
Searching	O(1)	O(n)
Duplicate Detection	O(1)	O(n)
Space Complexity: O(n + s), where n is the number of tracking numbers and s is the number of recorded hub scans.
3. Logistics Network Using Graphs (BFS and DFS)
A graph represents the logistics network, where each hub is a vertex and each direct route is an edge. BFS finds the route with the fewest hops, and DFS identifies all reachable hubs from the central depot.
Graph Representation – 10 Hubs
HUB01 - Central Depot
HUB02
HUB03
HUB04
HUB05
HUB06
HUB07
HUB08
HUB09
HUB10


Adjacency List
HUB01 → HUB02, HUB03
HUB02 → HUB01, HUB04, HUB05
HUB03 → HUB01, HUB06, HUB07
HUB04 → HUB02, HUB08
HUB05 → HUB02, HUB08
HUB06 → HUB03, HUB09
HUB07 → HUB03, HUB10
HUB08 → HUB04, HUB05, HUB09
HUB09 → HUB06, HUB08
HUB10 → HUB07


BFS-Based Shortest Route Pseudocode
START

FUNCTION BFS(graph, source, destination)

    CREATE an empty queue
    CREATE visited array
    CREATE parent array

    MARK source as visited
    ADD source to queue

    WHILE queue is not empty

        vertex = REMOVE front element from queue

        IF vertex == destination THEN
            BREAK
        END IF

        FOR each adjacent vertex

            IF adjacent vertex is not visited THEN

                MARK adjacent vertex as visited
                parent[adjacent vertex] = vertex

                ADD adjacent vertex to queue

            END IF

        END FOR

    END WHILE

    IF destination is not visited THEN
        PRINT "No Route Found"
        RETURN
    END IF

    TRACE parent array from destination to source

    PRINT shortest route

END FUNCTION

STOP


DFS-Based Reachability Pseudocode
START

CREATE visited array

FUNCTION DFS(vertex)

    MARK vertex as visited

    PRINT vertex

    FOR each adjacent vertex

        IF adjacent vertex is not visited THEN
            DFS(adjacent vertex)
        END IF

    END FOR

END FUNCTION

CALL DFS(HUB01)

STOP


Dry Run – BFS
Source: HUB01
Destination: HUB09

Step 1:
Visit HUB01

Step 2:
Visit HUB02, HUB03

Step 3:
Visit HUB04, HUB05, HUB06, HUB07

Step 4:
Visit HUB08, HUB09

Shortest Route:
HUB01 → HUB03 → HUB06 → HUB09

Total Hops: 3


Dry Run – DFS
Starting Hub: HUB01

Visited Hubs:
HUB01
HUB02
HUB04
HUB08
HUB05
HUB09
HUB06
HUB03
HUB07
HUB10


Sample Output
Total Hubs: 10

BFS Shortest Route:
HUB01 → HUB03 → HUB06 → HUB09

Minimum Hops: 3

DFS Reachable Hubs from HUB01:

HUB01, HUB02, HUB04, HUB08,
HUB05, HUB09, HUB06, HUB03,
HUB07, HUB10

Total Reachable Hubs: 10


Time and Space Complexity
Operation	Time Complexity	Space Complexity
Graph Creation	O(V + E)	O(V + E)
BFS Shortest Route	O(V + E)	O(V)
DFS Reachability	O(V + E)	O(V)
4. Finding the Highest Average 4-Hour Delivery Window Using Sliding Window
The sliding window technique identifies the continuous four-hour period with the highest average parcel count.
Pseudocode
START

READ hourlyParcelCounts[ ]

SET windowSize = 4

IF n < windowSize THEN
    PRINT "Insufficient Data"
    STOP
END IF

CALCULATE the sum of the first 4 elements

SET maxSum = windowSum
SET startIndex = 0

FOR i = windowSize TO n - 1

    windowSum = windowSum - hourlyParcelCounts[i - windowSize]

    windowSum = windowSum + hourlyParcelCounts[i]

    IF windowSum > maxSum THEN
        maxSum = windowSum
        startIndex = i - windowSize + 1
    END IF

END FOR

average = maxSum / windowSize

PRINT "Maximum Parcel Count:", maxSum
PRINT "Highest Average:", average
PRINT "Starting Hour:", startIndex + 1
PRINT "Ending Hour:", startIndex + windowSize

STOP


Example Input
Hourly Parcel Counts:

[120, 150, 180, 200, 160, 220, 240, 190]


Dry Run
Window 1:
120 + 150 + 180 + 200 = 650
Average = 162.5

Window 2:
150 + 180 + 200 + 160 = 690
Average = 172.5

Window 3:
180 + 200 + 160 + 220 = 760
Average = 190

Window 4:
200 + 160 + 220 + 240 = 820
Average = 205

Window 5:
160 + 220 + 240 + 190 = 810
Average = 202.5

Maximum Sum = 820
Maximum Average = 205


Sample Output
Highest Average Parcel Count: 205

Maximum Parcel Count: 820

Starting Hour: 4
Ending Hour: 7

Highest Average Delivery Window Found Successfully


Time and Space Complexity
- Time Complexity: O(n)
- Space Complexity: O(1)
5. Checking Delivery Route Palindrome Using Two Pointers
The two-pointer technique checks whether a delivery route description is a palindrome of hub codes. It ignores uppercase/lowercase differences and separators.
Pseudocode
START

READ routeDescription

SPLIT routeDescription into hub codes

REMOVE separators from each hub code
CONVERT all hub codes to uppercase

SET left = 0
SET right = number of hub codes - 1

SET isPalindrome = TRUE

WHILE left < right

    IF hubCodes[left] != hubCodes[right] THEN

        SET isPalindrome = FALSE
        BREAK

    END IF

    left = left + 1
    right = right - 1

END WHILE

IF isPalindrome == TRUE THEN
    PRINT "Delivery Route is Palindrome"
ELSE
    PRINT "Delivery Route is Not Palindrome"
END IF

STOP


Example Input
Route Description:

hub-a → HUB-B → HUB-A


Dry Run
Original Route:
hub-a → HUB-B → HUB-A

After Normalization:
HUBA, HUBB, HUBA

Step 1:
Left = HUBA
Right = HUBA
Both are Equal

Step 2:
Left = HUBB
Right = HUBB
Both are Equal

All Hub Codes Match.

Result: Palindrome


Sample Output
Input Route:
hub-a → HUB-B → HUB-A

Normalized Route:
HUBA, HUBB, HUBA

Delivery Route is Palindrome


Additional Test Case
Input:
HUB-A → HUB-B → HUB-C

Output:
Delivery Route is Not Palindrome


Time and Space Complexity
- Time Complexity: O(n)
- Space Complexity: O(n) for storing normalized hub codes.
Decision Table
Problem	Data Structure / Technique	Reason for Selection
Hub code management	Binary Search Tree (BST)	Supports insertion, searching, and height calculation of hub codes.
Parcel tracking	HashMap with Set	Stores tracking numbers and detects duplicate scans at the same hub.
Logistics network	Graph with BFS / DFS	Finds the route with the fewest hops and identifies reachable hubs.
Delivery window planning	Sliding Window	Finds the four-hour window with the highest average parcel count efficiently.
Route palindrome checking	Two Pointers	Compares hub codes from both ends while ignoring case and separators.

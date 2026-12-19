# Wall shapes for the Alley Arena, in world pixels (map is 1920 x 1920).
# Generated from Design/Alley Arena/alley_arena.blend: one box (rotated rectangle) per obstacle, see tools/blocky.py.
# Re-generate this file if the map layout changes.
extends RefCounted

const ARENA_SIZE := 1920.0

const WALLS := [
	# Bags_A
	[Vector2(127.3, 215.3), Vector2(190.6, 238.5), Vector2(174.9, 281.4), Vector2(111.6, 258.2)],
	# Bags_A.005
	[Vector2(923.6, 1092.8), Vector2(962.8, 1116.3), Vector2(928.1, 1174.1), Vector2(888.9, 1150.5)],
	# Bags_B.002
	[Vector2(1701.6, 581.8), Vector2(1761.5, 588.3), Vector2(1756.3, 635.7), Vector2(1696.5, 629.1)],
	# Bags_B.005
	[Vector2(1531.3, 1351.7), Vector2(1578.8, 1354.7), Vector2(1574.9, 1414.8), Vector2(1527.4, 1411.8)],
	# Bags_C
	[Vector2(1580.6, 1746.3), Vector2(1622.5, 1770.3), Vector2(1580.3, 1843.8), Vector2(1538.4, 1819.8)],
	# Bags_C.002
	[Vector2(615.3, 543.8), Vector2(645.3, 581.6), Vector2(579.0, 634.3), Vector2(549.0, 596.5)],
	# Bags_C.003
	[Vector2(225.2, 722.3), Vector2(264.8, 749.9), Vector2(216.2, 819.4), Vector2(176.6, 791.7)],
	# Bags_C.004
	[Vector2(1705.3, 231.0), Vector2(1721.3, 314.2), Vector2(1673.9, 323.3), Vector2(1657.9, 240.1)],
	# Bags_D.002
	[Vector2(1503.9, 36.7), Vector2(1551.7, 70.3), Vector2(1528.6, 103.1), Vector2(1480.8, 69.4)],
	# Bags_D.004
	[Vector2(579.8, 337.5), Vector2(620.4, 337.5), Vector2(620.4, 396.3), Vector2(579.8, 396.3)],
	# Barrel_1
	[Vector2(944.2, 454.9), Vector2(966.7, 497.0), Vector2(924.6, 519.5), Vector2(902.1, 477.4)],
	# Barrel_1.001
	[Vector2(265.5, 354.6), Vector2(310.7, 369.8), Vector2(295.4, 415.0), Vector2(250.2, 399.7)],
	# Barrel_1.003
	[Vector2(1136.8, 520.9), Vector2(1182.0, 536.2), Vector2(1166.7, 581.4), Vector2(1121.5, 566.1)],
	# Barrel_1.004
	[Vector2(1854.4, 746.9), Vector2(1887.8, 781.0), Vector2(1853.8, 814.4), Vector2(1820.4, 780.3)],
	# Barrel_2.002
	[Vector2(1402.5, 1041.2), Vector2(1411.3, 1088.0), Vector2(1364.4, 1096.8), Vector2(1355.6, 1049.9)],
	# Barrel_2.003
	[Vector2(269.7, 417.9), Vector2(314.5, 434.1), Vector2(298.3, 479.0), Vector2(253.4, 462.7)],
	# Barrel_2.005
	[Vector2(68.9, 1603.4), Vector2(99.4, 1640.1), Vector2(62.8, 1670.6), Vector2(32.3, 1633.9)],
	# Barrel_3
	[Vector2(625.1, 1701.4), Vector2(655.4, 1738.2), Vector2(618.6, 1768.5), Vector2(588.3, 1731.7)],
	# Barrel_3.002
	[Vector2(1113.5, 205.6), Vector2(1161.3, 205.6), Vector2(1161.3, 253.3), Vector2(1113.5, 253.3)],
	# Barrel_3.003
	[Vector2(1135.9, 119.6), Vector2(1176.7, 144.4), Vector2(1151.9, 185.2), Vector2(1111.2, 160.4)],
	# Barrel_4
	[Vector2(583.3, 1188.7), Vector2(630.8, 1193.2), Vector2(626.2, 1240.8), Vector2(578.7, 1236.2)],
	# Barrel_4.003
	[Vector2(635.3, 1637.4), Vector2(656.4, 1680.2), Vector2(613.5, 1701.3), Vector2(592.5, 1658.5)],
	# Barrel_4.004
	[Vector2(1354.4, 746.3), Vector2(1390.2, 777.9), Vector2(1358.7, 813.7), Vector2(1322.9, 782.1)],
	# Barrel_5.003
	[Vector2(1237.6, 286.8), Vector2(1257.8, 330.0), Vector2(1214.6, 350.2), Vector2(1194.4, 306.9)],
	# Barrel_6.001
	[Vector2(204.6, 53.7), Vector2(254.8, 53.7), Vector2(254.8, 92.5), Vector2(204.6, 92.5)],
	# Barrel_6.005
	[Vector2(588.2, 771.0), Vector2(625.6, 803.1), Vector2(601.1, 831.6), Vector2(563.7, 799.5)],
	# Barrel_7.002
	[Vector2(771.2, 1822.8), Vector2(790.0, 1866.7), Vector2(746.2, 1885.5), Vector2(727.3, 1841.7)],
	# Barrel_7.005
	[Vector2(1681.0, 73.7), Vector2(1692.0, 120.1), Vector2(1645.6, 131.1), Vector2(1634.5, 84.7)],
	# Barrel_8.002
	[Vector2(1568.7, 870.5), Vector2(1601.1, 889.7), Vector2(1575.9, 932.1), Vector2(1543.5, 912.9)],
	# Barrel_8.003
	[Vector2(1869.2, 1270.6), Vector2(1889.1, 1302.5), Vector2(1847.3, 1328.6), Vector2(1827.4, 1296.7)],
	# Barrel_8.004
	[Vector2(680.9, 830.2), Vector2(728.1, 844.6), Vector2(717.1, 880.6), Vector2(669.9, 866.2)],
	# Barrel_9
	[Vector2(131.5, 1400.1), Vector2(161.8, 1436.9), Vector2(125.0, 1467.3), Vector2(94.7, 1430.4)],
	# Barrier_A
	[Vector2(1807.2, 370.4), Vector2(1822.9, 397.5), Vector2(1753.0, 437.9), Vector2(1737.3, 410.7)],
	# Barrier_A.003
	[Vector2(381.5, 1820.5), Vector2(460.1, 1838.4), Vector2(453.2, 1869.0), Vector2(374.6, 1851.1)],
	# Barrier_B.006
	[Vector2(1857.5, 298.0), Vector2(1882.1, 317.5), Vector2(1832.0, 380.6), Vector2(1807.4, 361.1)],
	# Barrier_C.001
	[Vector2(182.1, 1335.8), Vector2(205.9, 1356.3), Vector2(153.2, 1417.4), Vector2(129.4, 1396.9)],
	# Barrier_C.002
	[Vector2(98.4, 1555.4), Vector2(143.7, 1622.1), Vector2(117.7, 1639.8), Vector2(72.4, 1573.1)],
	# Barrier_C.004
	[Vector2(915.2, 535.2), Vector2(940.4, 553.9), Vector2(892.4, 618.7), Vector2(867.2, 600.0)],
	# Barrier_C.005
	[Vector2(1826.8, 443.6), Vector2(1857.4, 450.6), Vector2(1839.3, 529.3), Vector2(1808.7, 522.2)],
	# Barrier_D
	[Vector2(1745.3, 1335.6), Vector2(1776.2, 1341.0), Vector2(1762.2, 1420.5), Vector2(1731.3, 1415.0)],
	# Barrier_D.002
	[Vector2(719.0, 1352.8), Vector2(797.4, 1371.8), Vector2(790.0, 1402.3), Vector2(711.6, 1383.3)],
	# Barrier_D.003
	[Vector2(1709.6, 689.8), Vector2(1752.8, 757.8), Vector2(1726.3, 774.7), Vector2(1683.1, 706.6)],
	# Car_Parked_A.001
	[Vector2(747.7, 136.6), Vector2(766.8, 298.6), Vector2(680.2, 308.8), Vector2(661.1, 146.9)],
	# Car_Parked_A.006
	[Vector2(329.5, 177.3), Vector2(442.2, 295.3), Vector2(379.1, 355.5), Vector2(266.5, 237.5)],
	# Car_Parked_B
	[Vector2(291.3, 1599.1), Vector2(456.4, 1599.1), Vector2(456.4, 1690.8), Vector2(291.3, 1690.8)],
	# Car_Parked_B.001
	[Vector2(775.7, 378.3), Vector2(856.1, 411.9), Vector2(793.1, 562.4), Vector2(712.7, 528.7)],
	# Car_Parked_B.003
	[Vector2(981.4, 1244.6), Vector2(1025.9, 1319.6), Vector2(885.6, 1402.7), Vector2(841.1, 1327.7)],
	# Car_Wreck_A.002
	[Vector2(1137.2, 1365.9), Vector2(1158.0, 1526.4), Vector2(1058.7, 1539.3), Vector2(1037.9, 1378.7)],
	# Car_Wreck_A.003
	[Vector2(197.7, 345.7), Vector2(206.8, 507.3), Vector2(106.9, 513.0), Vector2(97.7, 351.4)],
	# Car_Wreck_A.004
	[Vector2(155.6, 1106.1), Vector2(218.4, 1184.0), Vector2(92.3, 1285.6), Vector2(29.5, 1207.7)],
	# Car_Wreck_B.002
	[Vector2(1122.9, 680.2), Vector2(1219.3, 733.9), Vector2(1149.4, 859.1), Vector2(1053.1, 805.4)],
	# Car_Wreck_B.004
	[Vector2(312.7, 772.6), Vector2(405.3, 832.7), Vector2(327.2, 953.0), Vector2(234.7, 892.9)],
	# Car_Wreck_C
	[Vector2(1546.5, 653.9), Vector2(1617.9, 788.4), Vector2(1503.9, 848.9), Vector2(1432.5, 714.4)],
	# Car_Wreck_C.001
	[Vector2(1864.8, 1089.0), Vector2(1916.0, 1232.5), Vector2(1794.5, 1275.9), Vector2(1743.2, 1132.4)],
	# Car_Wreck_C.005
	[Vector2(1657.8, 1449.8), Vector2(1768.5, 1516.4), Vector2(1690.0, 1646.9), Vector2(1579.3, 1580.4)],
	# Container_A.004
	[Vector2(1552.0, 1138.6), Vector2(1791.6, 1212.9), Vector2(1760.3, 1313.9), Vector2(1520.7, 1239.6)],
	# Container_B.002
	[Vector2(236.7, 1167.8), Vector2(442.4, 1180.2), Vector2(436.2, 1283.1), Vector2(230.5, 1270.7)],
	# Container_B.003
	[Vector2(1383.2, 1153.6), Vector2(1554.3, 1268.4), Vector2(1496.9, 1354.0), Vector2(1325.8, 1239.1)],
	# Container_B.004
	[Vector2(1572.7, 1574.7), Vector2(1583.1, 1677.2), Vector2(1378.1, 1698.1), Vector2(1367.6, 1595.6)],
	# Container_B.005
	[Vector2(1509.7, 337.7), Vector2(1651.5, 487.2), Vector2(1576.7, 558.1), Vector2(1434.9, 408.6)],
	# Crate_A.002
	[Vector2(1427.6, 919.0), Vector2(1466.4, 949.3), Vector2(1436.1, 988.1), Vector2(1397.3, 957.8)],
	# Crate_A.004
	[Vector2(787.2, 667.1), Vector2(817.9, 705.7), Vector2(779.4, 736.4), Vector2(748.7, 697.8)],
	# Crate_B.002
	[Vector2(1456.1, 884.6), Vector2(1493.2, 902.3), Vector2(1475.7, 938.9), Vector2(1438.6, 921.2)],
	# Crate_B.004
	[Vector2(753.7, 706.7), Vector2(758.0, 747.1), Vector2(717.1, 751.4), Vector2(712.8, 711.0)],
	# Crate_C.002
	[Vector2(1437.0, 928.2), Vector2(1471.7, 941.4), Vector2(1458.8, 975.4), Vector2(1424.1, 962.1)],
	# Crate_C.004
	[Vector2(770.8, 737.1), Vector2(802.1, 757.2), Vector2(782.5, 787.8), Vector2(751.2, 767.7)],
	# Crate_D.001
	[Vector2(1035.9, 983.8), Vector2(1082.1, 983.8), Vector2(1082.1, 1029.9), Vector2(1035.9, 1029.9)],
	# Crate_D.002
	[Vector2(1409.1, 1360.7), Vector2(1424.7, 1403.0), Vector2(1382.5, 1418.5), Vector2(1367.0, 1376.2)],
	# Crate_E.002
	[Vector2(665.4, 1342.3), Vector2(710.3, 1345.3), Vector2(707.3, 1390.1), Vector2(662.4, 1387.1)],
	# Crate_E.005
	[Vector2(626.6, 397.7), Vector2(642.5, 439.7), Vector2(600.3, 455.6), Vector2(584.5, 413.6)],
	# Crate_F.002
	[Vector2(622.3, 1344.7), Vector2(660.4, 1353.7), Vector2(651.5, 1391.1), Vector2(613.4, 1382.1)],
	# Crate_F.005
	[Vector2(560.8, 398.3), Vector2(585.9, 428.3), Vector2(556.4, 453.0), Vector2(531.3, 423.0)],
	# Dumpster_A
	[Vector2(1837.2, 1728.9), Vector2(1879.8, 1771.5), Vector2(1806.9, 1844.4), Vector2(1764.3, 1801.8)],
	# Dumpster_A.002
	[Vector2(1146.3, 869.1), Vector2(1175.2, 921.9), Vector2(1084.8, 971.4), Vector2(1055.9, 918.6)],
	# Dumpster_B.002
	[Vector2(1574.5, 987.0), Vector2(1582.2, 1089.8), Vector2(1522.1, 1094.3), Vector2(1514.4, 991.5)],
	# Dumpster_B.003
	[Vector2(1708.9, 836.3), Vector2(1725.9, 937.9), Vector2(1666.5, 947.9), Vector2(1649.5, 846.2)],
	# Dumpster_B.005
	[Vector2(102.4, 68.8), Vector2(198.7, 105.5), Vector2(177.2, 161.8), Vector2(80.9, 125.1)],
	# Shack_A.002
	[Vector2(959.6, 1611.5), Vector2(1015.6, 1704.7), Vector2(905.4, 1770.9), Vector2(849.4, 1677.6)],
	# Shack_A.004
	[Vector2(255.8, 1735.2), Vector2(288.3, 1838.9), Vector2(165.7, 1877.3), Vector2(133.2, 1773.6)],
	# Shack_B.001
	[Vector2(1487.0, 1766.7), Vector2(1494.7, 1865.2), Vector2(1386.3, 1873.6), Vector2(1378.7, 1775.1)],
	# Shack_B.002
	[Vector2(1038.8, 1120.2), Vector2(1147.9, 1120.2), Vector2(1147.9, 1219.5), Vector2(1038.8, 1219.5)],
	# Shack_B.004
	[Vector2(741.2, 1493.8), Vector2(785.1, 1593.2), Vector2(694.7, 1633.1), Vector2(650.8, 1533.6)],
	# Wall_A.006
	[Vector2(1050.0, 320.5), Vector2(1127.2, 464.7), Vector2(1105.4, 476.3), Vector2(1028.2, 332.2)],
	# Wall_B
	[Vector2(329.8, 958.8), Vector2(354.5, 958.8), Vector2(354.5, 1104.4), Vector2(329.8, 1104.4)],
	# Wall_B.001
	[Vector2(1625.7, 1775.8), Vector2(1760.1, 1831.8), Vector2(1750.6, 1854.5), Vector2(1616.2, 1798.5)],
	# Wall_B.002
	[Vector2(586.2, 40.8), Vector2(609.0, 50.2), Vector2(553.9, 184.9), Vector2(531.1, 175.6)],
	# Wall_B.004
	[Vector2(1878.2, 1609.0), Vector2(1890.3, 1630.4), Vector2(1763.5, 1701.9), Vector2(1751.4, 1680.4)],
	# Wall_B.006
	[Vector2(927.4, 880.4), Vector2(952.0, 881.7), Vector2(944.0, 1027.1), Vector2(919.4, 1025.8)],
	# Wall_C.003
	[Vector2(883.9, 1155.2), Vector2(887.3, 1179.6), Vector2(752.0, 1198.7), Vector2(748.6, 1174.2)],
	# Wall_C.004
	[Vector2(497.3, 14.7), Vector2(519.9, 24.5), Vector2(465.9, 150.0), Vector2(443.3, 140.3)],
	# Lamp_A_Pole
	[Vector2(1796.5, 251.9), Vector2(1798.5, 259.7), Vector2(1790.8, 261.7), Vector2(1788.7, 253.9)],
	# Lamp_A_Pole.002
	[Vector2(1842.3, 1372.4), Vector2(1850.3, 1373.4), Vector2(1849.4, 1381.3), Vector2(1841.4, 1380.4)],
	# Lamp_B_Pole.002
	[Vector2(113.4, 277.0), Vector2(118.4, 283.2), Vector2(112.2, 288.3), Vector2(107.1, 282.1)],
	# Lamp_B_Pole.003
	[Vector2(1660.8, 1383.3), Vector2(1662.0, 1391.3), Vector2(1654.0, 1392.5), Vector2(1652.8, 1384.5)],
	# Lamp_B_Pole.004
	[Vector2(80.0, 1339.9), Vector2(80.4, 1348.0), Vector2(72.4, 1348.4), Vector2(72.0, 1340.4)],
	# Lamp_C_Pole.002
	[Vector2(1838.9, 527.4), Vector2(1846.6, 529.6), Vector2(1844.5, 537.3), Vector2(1836.7, 535.2)],
	# Lamp_C_Pole.003
	[Vector2(999.9, 560.5), Vector2(1005.9, 565.8), Vector2(1000.5, 571.8), Vector2(994.6, 566.5)],
	# Lamp_C_Pole.004
	[Vector2(775.4, 72.0), Vector2(775.9, 80.0), Vector2(767.9, 80.5), Vector2(767.4, 72.5)],
	# Lamp_C_Pole.005
	[Vector2(416.9, 401.6), Vector2(422.0, 407.7), Vector2(415.8, 412.8), Vector2(410.7, 406.7)],
	# Lamp_D_Pole.001
	[Vector2(1441.5, 116.2), Vector2(1447.7, 121.4), Vector2(1442.5, 127.6), Vector2(1436.3, 122.4)],
	# Lamp_D_Pole.002
	[Vector2(1755.4, 391.5), Vector2(1761.0, 397.2), Vector2(1755.3, 402.9), Vector2(1749.7, 397.2)],
]

# Height of each wall in metres (from the .blend), for the 2.5D shadows.
const HEIGHTS := [
	0.80, 0.80, 0.80, 0.80, 0.80, 0.80, 0.80, 0.80, 0.80, 0.80,
	1.32, 1.32, 1.32, 1.32, 1.32, 1.32, 1.32, 1.32, 1.32, 1.32,
	1.32, 1.32, 1.32, 1.32, 1.09, 1.09, 1.32, 1.32, 1.09, 1.09,
	1.09, 1.32, 1.08, 1.08, 1.08, 1.08, 1.08, 1.08, 1.08, 1.08,
	1.08, 1.08, 1.50, 1.50, 1.50, 1.50, 1.50, 1.57, 1.57, 1.57,
	1.57, 1.57, 1.57, 1.57, 1.57, 3.05, 3.05, 3.05, 3.05, 3.05,
	1.32, 1.32, 1.08, 1.08, 2.28, 2.28, 1.20, 1.20, 1.20, 1.20,
	1.02, 1.02, 1.95, 1.95, 1.95, 1.95, 1.95, 3.00, 3.00, 3.00,
	3.00, 3.00, 1.68, 1.68, 1.68, 1.68, 1.68, 1.68, 1.68, 1.68,
	3.60, 3.60, 3.60, 3.60, 3.60, 3.60, 3.60, 3.60, 3.60, 3.60,
	3.60,
]


# Spawn points: open spots at least 90 px from any wall, spread across the map.
const SPAWNS := [
	Vector2(800, 960),
	Vector2(1560, 200),
	Vector2(1280, 1760),
	Vector2(1720, 1040),
	Vector2(240, 1520),
	Vector2(160, 640),
	Vector2(880, 280),
	Vector2(760, 1720),
	Vector2(1280, 640),
	Vector2(1240, 1200),
	Vector2(200, 1000),
]

# Parked cars with working headlights (positions of the Headlight meshes in the .blend).
# wall = index into WALLS, dir = the way the car faces.
const CARS := [
	{"name": "Car_Parked_B", "broken_at": Vector2(239.4, 1547.7), "wall": 44, "dir": Vector2(-0.999, -0.035), "lights": [Vector2(295.0, 1617.8), Vector2(293.3, 1666.5)]},
	{"name": "Car_Parked_A.001", "broken_at": Vector2(611.4, 86.5), "wall": 42, "dir": Vector2(0.117, 0.993), "lights": [Vector2(699.1, 304.8), Vector2(747.5, 299.1)]},
	{"name": "Car_Parked_A.006", "broken_at": Vector2(219.2, 130.4), "wall": 43, "dir": Vector2(0.691, 0.723), "lights": [Vector2(391.8, 340.9), Vector2(427.0, 307.2)]},
	{"name": "Car_Parked_B.001", "broken_at": Vector2(666.4, 329.6), "wall": 45, "dir": Vector2(-0.386, 0.922), "lights": [Vector2(731.1, 534.5), Vector2(776.1, 553.3)]},
	{"name": "Car_Parked_B.003", "broken_at": Vector2(792.8, 1198.4), "wall": 46, "dir": Vector2(0.860, -0.510), "lights": [Vector2(1014.6, 1304.0), Vector2(989.7, 1262.0)]},
]

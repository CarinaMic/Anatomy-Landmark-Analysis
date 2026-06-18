# Anatomy Landmark Detection

## Overview
This MATLAB project identifies anatomical landmarks on triangulated STL surfaces, with a focus on pelvic anatomy. The workflow is based on interactive region-of-interest (ROI) selection, curvature-based landmark area extraction, connected-area analysis, and area-weighted landmark point definition.
Although the class was developed for orthopaedic and biomechanical research on pelvic models, it can also be adapted to other anatomical structures represented as triangulated STL meshes. The project supports the localisation of characteristic anatomical regions by combining manual ROI selection with previously calculated curvature information.

## Key Features:
1. **Interactive ROI Definition**  Cuboid-based selection of anatomical landmark regions  
2. **ROI Mesh Extraction**  Identification of vertices and faces inside the selected ROI  
3. **Curvature-Based Landmark Extraction** Extraction of curvature (different curvature input types)
4. **Closed Landmark Area Detection**  Identification of candidate faces around high-curvature vertices  
5. **Automatic Landmark Area Selection**  Selection of relevant connected landmark area
6. **Landmark Point Definition** Definition of the final landmark point

## How to Use:
1. **Code Structure:** The `Landmark` class can be integrated into a corresponding main script. The key parts of the code are extracted into individual functions for reuse. 
2. **Import STL Data:** Import the anatomical model in STL format. 
3. **Define Landmark ROI:** Use the cuboid ROI tool to interactively select the approximate anatomical landmark region on the STL surface.
4. **Extract Vertices and Faces in ROI:** The class identifies all vertices and faces inside the selected ROI. Boundary vertices and boundary faces are also detected.
5. **Extract Curvature Information:** Curvature values from a separate curvature analysis can be extracted for the selected ROI. 
6. **Detect Closed Landmark Areas:** High-curvature vertices or faces are used to identify connected candidate landmark regions.
7. **Select Landmark Area:** The class automatically selects the most relevant connected area based on size and mean curvature.
8. **Calculate Landmark Point:** The final landmark is defined as the STL vertex closest to the area-weighted centroid of the selected landmark area.

## Use Cases:
- **Orthopaedics/Biomechanics**: Anatomical landmark detection on pelvic STL models  
- **General morphology**: Identification of reproducible reference points on anatomical surfaces

## Benefits:
- Combines interactive ROI selection with automatic curvature-based landmark detection  
- Provides connected-area analysis to separate candidate landmark regions  
- Modular MATLAB class structure for integration into existing anatomy analysis workflows  

## Compatibility:
This class is compatible with MATLAB and can easily be integrated into existing workflows for analysing the curvature of anatomical models. It is optimised for MATLAB 2024a but should be compatible with the most recent versions of MATLAB.

**Toolboxes required**:
- Image Processing Toolbox, for interactive ROI tools such as `drawcuboid` and `inROI`

## Disclaimer:
This MATLAB class is provided for educational and research purposes. Users should ensure that the class meets their specific analysis requirements and validate all landmark results for their own anatomical models and applications. The code is provided "as-is," and the author assumes no responsibility for its use or any consequences thereof.

## Keywords:
biomedical modeling, anatomical landmarks, pelvis, stl, mesh processing, region of interest, roi, curvature, landmark detection, triangulation, orthopaedics, biomechanics, surface analysis, MATLAB

## References:
- K. Subburaj, B. Ravi, and M. G. Agarwal, “3D shape reasoning for identifying anatomical landmarks,” Ph.D. dissertation, 2008.  
- K. Subburaj, B. Ravi, and M. Agarwal, “Automated identification of anatomical landmarks on 3D bone models reconstructed from CT scan images,” *Computerized Medical Imaging and Graphics*, vol. 33, no. 5, pp. 359–368, 2009.  

## Cite As:
- Carina Micheler (2026). *Anatomy Landmark Analysis* (https://de.mathworks.com/matlabcentral/fileexchange/184098-anatomy-landmark-analysis), MATLAB Central File Exchange. Abgerufen 18. Juni 2026. 

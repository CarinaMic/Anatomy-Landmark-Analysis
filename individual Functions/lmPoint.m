% Landmark point
%
% Input:    pelvisNum:   Number/index of pelvis
%           landmark:    Name of landmark region
%           curve:       Curvature type
%           stlData:     STL triangulation data
%                       - ConnectivityList: faces
%                       - Points: vertices / point coordinates
%           area:        Struct with selected landmark area:
%                       - selectionVertices
%                       - selectedFaces
%
% Output:   area: Struct with landmark area data:
%                       - selectedFaceArea
%                       - selectedFaceCentre
%                       - lmArea
%                       - centroid_LMarea
%           lm: Struct with landmark point:
%                       - lmPoint

function [area, lm] = lmPoint(pelvisNum, landmark, curve, stlData, area)

% Basic data
vertices = stlData.Points;
selectionVertices = area.(curve).selectionVertices(:);
selectedFaces = area.(curve).selectedFaces;

if isempty(selectionVertices)
    warning('No selected vertices found: pelvis %d, landmark %s, curve %s.', ...
        pelvisNum, landmark, curve);
    return;
end

% Calculate area and face centre for each selected triangle
nFaces = size(selectedFaces, 1);
selectedFaceArea = zeros(nFaces, 1);
selectedFaceCentre = zeros(nFaces, 3);

for f = 1:nFaces
    p1 = vertices(selectedFaces(f, 1), :);
    p2 = vertices(selectedFaces(f, 2), :);
    p3 = vertices(selectedFaces(f, 3), :);

    edge1 = p2 - p1;
    edge2 = p3 - p1;

    selectedFaceArea(f, 1) = 0.5 * norm(cross(edge1, edge2));
    selectedFaceCentre(f, :) = mean([p1; p2; p3], 1);
end

lmArea = sum(selectedFaceArea, 'all');

% Area-weighted centroid of selected landmark area
areaWeight = selectedFaceArea ./ lmArea;
centroid_LMarea = sum(selectedFaceCentre .* areaWeight, 1);

% Nearest STL vertex to centroid
selectionVerticesCo = vertices(selectionVertices, :);
distanceCentroid = vecnorm(selectionVerticesCo - centroid_LMarea, 2, 2);
[~, minIdx] = min(distanceCentroid);
landmarkVertex = selectionVertices(minIdx);
landmarkPoint = vertices(landmarkVertex, :);

% Store results
area.(curve).selectedFaceArea = selectedFaceArea;
area.(curve).selectedFaceCentre = selectedFaceCentre;
area.(curve).lmArea = lmArea;
area.(curve).centroid_LMarea = centroid_LMarea;
lm.(curve).lmPoint = landmarkPoint;

disp(['landmark defined: pelvis ', num2str(pelvisNum), ', landmark: ', char(landmark)])

end
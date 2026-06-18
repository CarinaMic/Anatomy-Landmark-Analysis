% Vertices and faces in ROI
%
% Input:    pelvisNum:   Number/index of pelvis
%           landmark:    Name of landmark region
%           stlData:     STL triangulation data
%                       - ConnectivityList: faces
%                       - Points: vertices / point coordinates
%           roi:         Struct with landmark region of interest:
%                       - verticesROI: logical vector indicating vertices inside ROI
%
% Output:   roi: Struct with vertices and faces in ROI:
%                       - verticesROI
%                       - verticesROIidx
%                       - facesROI
%                       - facesROIidx
%                       - bouFacesROIidx
%                       - bouFacesROI
%                       - bouVerticesROIidx
%                       - bouVerticesROI

function roi = insideROI(pelvisNum, landmark, stlData, roi)

% Total: vertices and faces structure of the total pelvis

% Row number of the vertices in ROI
roi.verticesROIidx = find(roi.verticesROI);

% Faces structure with vertices in ROI (logical)
[facesStructROI,~] = ismember(stlData.ConnectivityList,roi.verticesROIidx);
% Faces which are complete in ROI (all vertices of the face in ROI)
roi.facesROI = facesStructROI(:,1) & facesStructROI(:,2) & facesStructROI(:,3);
roi.facesROIidx = find(roi.facesROI);
% Faces structure with vertices in ROI
%facesVerticesROI = stlData.ConnectivityList(roi.facesROIidx,:);

% Identify boundary vertices / faces
% Edge: triangular side (combination of two vertices) only once in row of faces list
faces = stlData.ConnectivityList(roi.facesROIidx,:);
vertices = stlData.Points;

% Extract all edges from the faces
edges = [faces(:, [1,2]); faces(:, [2,3]); faces(:, [3,1])];
sortedEdges = sort(edges, 2);

% Identify unique edges and their counts
[uniqueEdges, ~, edgeIndices] = unique(sortedEdges, 'rows');
edgeCounts = accumarray(edgeIndices, 1);

% Boundary edges appear only once
isBoundaryEdge = edgeCounts == 1;
boundaryEdges = uniqueEdges(isBoundaryEdge, :);

% Find faces that include boundary edges
boundaryFaces = false(size(faces,1), 1);
for i = 1:size(faces,1)
    faceEdges = sort([faces(i, [1, 2]); faces(i, [2, 3]); faces(i, [3, 1])], 2);
    % Check if any of the face's edges are boundary edges
    if any(ismember(faceEdges, boundaryEdges, 'rows'))
        boundaryFaces(i) = true;
    end
end

% Boundary faces
roi.bouFacesROIidx = find(boundaryFaces);
roi.bouFacesROI = faces(boundaryFaces,:);
% Boundary vertices
roi.bouVerticesROIidx = unique(boundaryEdges(:)); % Flatten the array and then find unique vertices
roi.bouVerticesROI = vertices(roi.bouVerticesROIidx,:);

disp(['landmark region: pelvis ',num2str(pelvisNum), ', landmark: ', landmark])

end
% Extract curvature
%
% Input:    pelvisNum:       Number/index of pelvis
%           landmark:        Name of landmark region
%           curve:           Curvature type to extract
%                           - 'normalVertexFace'
%                           - 'normalFace'
%                           - 'cMeanVertexFace'
%                           - 'cMeanFace'
%                           - 'gauss'
%           curveData:       Struct with curvature data
%           rangePercent:    Percentage range of maximum curvature values
%           facesROI:        Logical vector indicating faces inside ROI
%           verticesROI:     Logical vector indicating vertices inside ROI
%           stlData:         STL triangulation data
%                           - ConnectivityList: faces
%                           - Points: vertices / point coordinates
%
% Output:   curveStruct: Struct with extracted curvature data

function curveStruct = extractCurve(pelvisNum,landmark,curve,curveData,rangePercent,facesROI,verticesROI,stlData)

switch curve
    case 'normalVertexFace'
        curveType = 'normal';
        curveStruct.(curve).vertex = curveData.(curveType).vertex(verticesROI,:);
        curveStruct.(curve).vertexFace = curveData.(curveType).vertexFace(facesROI,:);
        curveStruct.(curve).normVertexFace = curveData.(curveType).normVertexFace(facesROI,:); % normalised
        curveStruct.(curve).RGBnormVertexFace = curveData.(curveType).RGBnormVertexFace(facesROI,:); % normalised RGB
        % Curvature range (vertices)
        [ascendCurve, ascendCurveIdx] = sort(curveStruct.(curve).vertex);
        [~, curveRange(2,1)] = max(ascendCurve);
        curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(curveStruct.(curve).vertex,1));
        % Convert local ROI vertex indices to global STL vertex indices
        localToGlobalIdx = find(verticesROI);
        globalSortedIdx = localToGlobalIdx(ascendCurveIdx);
        curveStruct.(curve).rangeVertexIdx = sort(globalSortedIdx(curveRange(1):curveRange(2),1));

    case 'normalFace'
        curveType = 'normal';
        curveStruct.(curve).face = curveData.(curveType).face(facesROI,:);
        curveStruct.(curve).normFace = curveData.(curveType).normFace(facesROI,:); % normalised
        curveStruct.(curve).RGBnormFace = curveData.(curveType).RGBnormFace(facesROI,:); % normalised RGB
        % Curvature range based on faces
        [ascendCurve, ascendCurveIdx] = sort(curveStruct.(curve).face);
        [~, curveRange(2,1)] = max(ascendCurve);
        curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(curveStruct.(curve).face,1));
        % Local face indices inside ROI
        faceRangeIdxLocal = sort(ascendCurveIdx(curveRange(1):curveRange(2),1));
        % Convert local ROI face indices to global face row indices
        localToGlobalFaces = find(facesROI);
        faceRangeIdxGlobal = localToGlobalFaces(faceRangeIdxLocal);
        % Get global vertex indices of these selected faces
        rangeFacesVertices = stlData.ConnectivityList(faceRangeIdxGlobal, :);
        % Store global face indices
        curveStruct.(curve).rangeFaceIdx = faceRangeIdxGlobal;
        % Store global vertex indices of all selected faces
        curveStruct.(curve).rangeFaceVertexIdx = unique(rangeFacesVertices(:));

    case 'cMeanVertexFace'
        curveType = 'cMean';
        curveStruct.(curve).vertex = curveData.(curveType).vertex(verticesROI,:);
        curveStruct.(curve).vertexFace = curveData.(curveType).vertexFace(facesROI,:);
        curveStruct.(curve).normVertexFace = curveData.(curveType).normVertexFace(facesROI,:); % normalised
        curveStruct.(curve).RGBnormVertexFace = curveData.(curveType).RGBnormVertexFace(facesROI,:); % normalised RGB
        % Curvature range (vertices)
        [ascendCurve, ascendCurveIdx] = sort(curveStruct.(curve).vertex);
        [~, curveRange(2,1)] = max(ascendCurve);
        curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(curveStruct.(curve).vertex,1));
        % Convert local ROI vertex indices to global STL vertex indices
        localToGlobalIdx = find(verticesROI);
        globalSortedIdx = localToGlobalIdx(ascendCurveIdx);
        curveStruct.(curve).rangeVertexIdx = sort(globalSortedIdx(curveRange(1):curveRange(2),1));

    case 'cMeanFace'
        curveType = 'cMean';
        curveStruct.(curve).face = curveData.(curveType).face(facesROI,:);
        curveStruct.(curve).normFace = curveData.(curveType).normFace(facesROI,:); % normalised
        curveStruct.(curve).RGBnormFace = curveData.(curveType).RGBnormFace(facesROI,:); % normalised RGB
        % Curvature range based on faces
        [ascendCurve, ascendCurveIdx] = sort(curveStruct.(curve).face);
        [~, curveRange(2,1)] = max(ascendCurve);
        curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(curveStruct.(curve).face,1));
        % Local face indices inside ROI
        faceRangeIdxLocal = sort(ascendCurveIdx(curveRange(1):curveRange(2),1));
        % Convert local ROI face indices to global face row indices
        localToGlobalFaces = find(facesROI);
        faceRangeIdxGlobal = localToGlobalFaces(faceRangeIdxLocal);
        % Get global vertex indices of these selected faces
        rangeFacesVertices = stlData.ConnectivityList(faceRangeIdxGlobal, :);
        % Store global face indices
        curveStruct.(curve).rangeFaceIdx = faceRangeIdxGlobal;
        % Store global vertex indices of all selected faces
        curveStruct.(curve).rangeFaceVertexIdx = unique(rangeFacesVertices(:));

    case 'gauss'
        curveType = 'gauss';
        curveStruct.(curve).vertex = curveData.(curveType).vertex(verticesROI,:);
        curveStruct.(curve).vertexFace = curveData.(curveType).vertexFace(facesROI,:);
        curveStruct.(curve).normVertexFace = curveData.(curveType).normVertexFace(facesROI,:); % normalised
        curveStruct.(curve).RGBnormVertexFace = curveData.(curveType).RGBnormVertexFace(facesROI,:); % normalised RGB
        % Curvature range (vertices)
        [ascendCurve, ascendCurveIdx] = sort(curveStruct.(curve).vertex);
        [~, curveRange(2,1)] = max(ascendCurve);
        curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(curveStruct.(curve).vertex,1));
        % Convert local ROI vertex indices to global STL vertex indices
        localToGlobalIdx = find(verticesROI);
        globalSortedIdx = localToGlobalIdx(ascendCurveIdx);
        curveStruct.(curve).rangeVertexIdx = sort(globalSortedIdx(curveRange(1):curveRange(2),1));
end

disp(['landmark region with curve: pelvis ',num2str(pelvisNum), ', landmark: ', landmark])

end
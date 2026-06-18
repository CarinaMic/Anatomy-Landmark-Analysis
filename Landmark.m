 classdef Landmark
    % Landmark class for all defined anatomical landmarks on the pelvis
    
    % Developed by C.Micheler,
    % Department of Orthopaedics and Sportorthopaedics, TUM School of Medicine and Health, Klinikum rechts der Isar, Technical University of Munich
    % Institute for Machine Tools and Industrial Management, TUM School of Engineering and Design, Technical University of Munich

    
    properties 
        roi = struct();         % Region of intereset
        curve = struct()        % Curvature of the landmark area (extraction)
        area = struct();        % Area of landmark in ROI
        lm = struct();          % Landmark
    end
    
    methods
        %% Constructer: generate object
        function obj = Landmark()
            disp('class landmark initialized')
        end  

        %% Specify landmark area (cuboid)
        function obj = cuboidROI(obj,pelvisNum,landmark,stlData) 

            fig = figure;
            daspect([1 1 1]); % Axis ratio
            patch('Faces',stlData.ConnectivityList,'Vertices',stlData.Points,...
                'FaceColor',[0.9 0.75 0.68], ...    % Face color
                'FaceAlpha',1,...                   % Transparency of the faces
                'EdgeColor','none',...              % Edge color
                'EdgeAlpha',0.25,...                % Transparency of the edges
                ... % Ligthing for 3d effect
                'FaceLighting', 'gouraud', ...      % Choose a lighting algorithm
                'AmbientStrength', 0.5);
            light('Position', [1 1 5], 'Style', 'infinite');
            grid minor
            view(3);            % Incl. rotate3d with the mouse
            title(landmark);
            
            xl = xlim;          % Return x-axis limits
            yl = ylim;          % Return y-axis limits
            zl = zlim;          % Return z-axis limits
            xl_min = sum(xl)/2; % Return x-axis limits
            yl_min = sum(yl)/2; % Return y-axis limits
            zl_min = sum(zl)/2; % Return z-axis limits
            axisAdd = 40;
            axis([xl(1,1)-axisAdd xl(1,2)+axisAdd yl(1,1)-axisAdd yl(1,2)+axisAdd ...
                zl(1,1)-axisAdd zl(1,2)+axisAdd]);
                        
            % See all arguments of drawcuboid: https://de.mathworks.com/help/images/ref/drawcuboid.html
            % ROI-based processing (region of interest): 
            % https://de.mathworks.com/help/images/roi-based-processing.html?s_tid=CRUX_lftnav
            % https://de.mathworks.com/help/images/ref/drawcuboid.html
            % https://de.mathworks.com/help/images/ref/drawrectangle.html
            cub = drawcuboid('Color',[0 0 1],...
                'Deletable',false,...
                'EdgeAlpha',0.8,...
                'FaceAlpha',0.25,...
                'FaceColorOnHover','g',...
                'InteractionsAllowed','translate',...
                'Position',[xl_min,yl_min,zl_min,40,40,40],...
                'ScrollWheelDuringDraw','none');
            hold on

            % Determine vertices in ROI (region of interest)
            % https://de.mathworks.com/help/images/ref/inroi.html
            % Vertices in ROI (logical)
            vertices_ROI = inROI(cub,stlData.Points(:,1),stlData.Points(:,2),...
                stlData.Points(:,3)); 

            % Plot vertices in ROI
            points = scatter3(stlData.Points(vertices_ROI,1),stlData.Points(vertices_ROI,2),stlData.Points(vertices_ROI,3), ...
                5, 'r', 'filled', 'MarkerFaceAlpha', 0.07, 'MarkerEdgeAlpha', 0.07);
   
            % Buttons:
            % https://de.mathworks.com/help/matlab/ref/uicontrol.html
            % https://de.mathworks.com/help/matlab/creating_guis/write-callbacks-using-the-programmatic-workflow.html
            % https://de.mathworks.com/help/matlab/ref/matlab.ui.control.uicontrol-properties.html
            confirmButton = uicontrol('Parent',fig,'Style','togglebutton','String','CONFIRM',...
                'FontWeight','bold','Units','Pixels','Position',[18 20 100 22]);

            while confirmButton.Value == 0
              % Determine vertices in ROI after positioning
              % Vertices in ROI (logical)
              vertices_ROI = inROI(cub,stlData.Points(:,1),stlData.Points(:,2),...
                  stlData.Points(:,3)); 
              % Position of the cuboid: x,y,z,width,height,depth
              obj.roi.position = cub.Position;

              % Refresh plot / vertices in ROI
              set(points, 'XData', stlData.Points(vertices_ROI,1), ...
                  'YData', stlData.Points(vertices_ROI,2), 'ZData', stlData.Points(vertices_ROI,3));
              drawnow;   

              pause(0.1);
            end

            % Store in object
            obj.roi.verticesROI = vertices_ROI; % logical
            % Plot is closed
            close(fig) 

            disp(['landmark region defined: pelvis ', num2str(pelvisNum), ', landmark: ', landmark])

        end

        %% Vertices and faces in ROI 
        function obj = insideROI(obj,pelvisNum,landmark,stlData)
            % Total: vertices and faces structure of the total pelvis

            % Row number of the vertices in ROI
            obj.roi.verticesROIidx = find(obj.roi.verticesROI);   
            
            % Faces structure with vertices in ROI (logical)
            [facesStructROI,~] = ismember(stlData.ConnectivityList,obj.roi.verticesROIidx); 
            % Faces which are complete in ROI (all vertices of the face in ROI)
            obj.roi.facesROI = facesStructROI(:,1) & facesStructROI(:,2) & facesStructROI(:,3);
            obj.roi.facesROIidx = find(obj.roi.facesROI); 
            % Faces structure with vertices in ROI
            %facesVerticesROI = stlData.ConnectivityList(obj.roi.facesROIidx,:);    

            % Identify boundary vertices / faces
            % Edge: triangular side (combination of two vertices) only once in row of faces list
            faces = stlData.ConnectivityList(obj.roi.facesROIidx,:);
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
            obj.roi.bouFacesROIidx = find(boundaryFaces);
            obj.roi.bouFacesROI = faces(boundaryFaces,:);
            % Boundary vertices
            obj.roi.bouVerticesROIidx = unique(boundaryEdges(:)); % Flatten the array and then find unique vertices
            obj.roi.bouVerticesROI = vertices(obj.roi.bouVerticesROIidx,:);

            disp(['landmark region: pelvis ',num2str(pelvisNum), ', landmark: ', landmark])
            
        end

        %% Extract curvature 
        function obj = extractCurve(obj,pelvisNum,landmark,curve,curveData,rangePercent,facesROI,verticesROI,stlData)

            switch curve
                case 'normalVertexFace'
                    curveType = 'normal';
                    obj.curve.(curve).vertex = curveData.(curveType).vertex(verticesROI,:);
                    obj.curve.(curve).vertexFace = curveData.(curveType).vertexFace(facesROI,:);
                    obj.curve.(curve).normVertexFace = curveData.(curveType).normVertexFace(facesROI,:); % normalised
                    obj.curve.(curve).RGBnormVertexFace = curveData.(curveType).RGBnormVertexFace(facesROI,:); % normalised RGB
                    % Curvature range (vertices)
                    [ascendCurve, ascendCurveIdx] = sort(obj.curve.(curve).vertex);
                    [~, curveRange(2,1)] = max(ascendCurve);
                    curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(obj.curve.(curve).vertex,1));
                    % Convert local ROI vertex indices to global STL vertex indices
                    localToGlobalIdx = find(verticesROI);
                    globalSortedIdx = localToGlobalIdx(ascendCurveIdx);
                    obj.curve.(curve).rangeVertexIdx = sort(globalSortedIdx(curveRange(1):curveRange(2),1));

                case 'normalFace'
                    curveType = 'normal';
                    obj.curve.(curve).face = curveData.(curveType).face(facesROI,:);
                    obj.curve.(curve).normFace = curveData.(curveType).normFace(facesROI,:); % normalised
                    obj.curve.(curve).RGBnormFace = curveData.(curveType).RGBnormFace(facesROI,:); % normalised RGB
                    % Curvature range based on faces
                    [ascendCurve, ascendCurveIdx] = sort(obj.curve.(curve).face);
                    [~, curveRange(2,1)] = max(ascendCurve);
                    curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(obj.curve.(curve).face,1));
                    % Local face indices inside ROI
                    faceRangeIdxLocal = sort(ascendCurveIdx(curveRange(1):curveRange(2),1));
                    % Convert local ROI face indices to global face row indices
                    localToGlobalFaces = find(facesROI);
                    faceRangeIdxGlobal = localToGlobalFaces(faceRangeIdxLocal);
                    % Get global vertex indices of these selected faces
                    rangeFacesVertices = stlData.ConnectivityList(faceRangeIdxGlobal, :);
                    % Store global face indices
                    obj.curve.(curve).rangeFaceIdx = faceRangeIdxGlobal;
                    % Store global vertex indices of all selected faces
                    obj.curve.(curve).rangeFaceVertexIdx = unique(rangeFacesVertices(:)); 

                case 'cMeanVertexFace'
                    curveType = 'cMean';
                    obj.curve.(curve).vertex = curveData.(curveType).vertex(verticesROI,:);
                    obj.curve.(curve).vertexFace = curveData.(curveType).vertexFace(facesROI,:);
                    obj.curve.(curve).normVertexFace = curveData.(curveType).normVertexFace(facesROI,:); % normalised
                    obj.curve.(curve).RGBnormVertexFace = curveData.(curveType).RGBnormVertexFace(facesROI,:); % normalised RGB
                    % Curvature range (vertices)
                    [ascendCurve, ascendCurveIdx] = sort(obj.curve.(curve).vertex);
                    [~, curveRange(2,1)] = max(ascendCurve);
                    curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(obj.curve.(curve).vertex,1));
                    % Convert local ROI vertex indices to global STL vertex indices
                    localToGlobalIdx = find(verticesROI);
                    globalSortedIdx = localToGlobalIdx(ascendCurveIdx);
                    obj.curve.(curve).rangeVertexIdx = sort(globalSortedIdx(curveRange(1):curveRange(2),1));

                case 'cMeanFace'
                    curveType = 'cMean';
                    obj.curve.(curve).face = curveData.(curveType).face(facesROI,:);
                    obj.curve.(curve).normFace = curveData.(curveType).normFace(facesROI,:); % normalised
                    obj.curve.(curve).RGBnormFace = curveData.(curveType).RGBnormFace(facesROI,:); % normalised RGB
                    % Curvature range based on faces
                    [ascendCurve, ascendCurveIdx] = sort(obj.curve.(curve).face);
                    [~, curveRange(2,1)] = max(ascendCurve);
                    curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(obj.curve.(curve).face,1));
                    % Local face indices inside ROI
                    faceRangeIdxLocal = sort(ascendCurveIdx(curveRange(1):curveRange(2),1));
                    % Convert local ROI face indices to global face row indices
                    localToGlobalFaces = find(facesROI);
                    faceRangeIdxGlobal = localToGlobalFaces(faceRangeIdxLocal);
                    % Get global vertex indices of these selected faces
                    rangeFacesVertices = stlData.ConnectivityList(faceRangeIdxGlobal, :);
                    % Store global face indices
                    obj.curve.(curve).rangeFaceIdx = faceRangeIdxGlobal;
                    % Store global vertex indices of all selected faces
                    obj.curve.(curve).rangeFaceVertexIdx = unique(rangeFacesVertices(:)); 

                case 'gauss'
                    curveType = 'gauss';
                    obj.curve.(curve).vertex = curveData.(curveType).vertex(verticesROI,:);
                    obj.curve.(curve).vertexFace = curveData.(curveType).vertexFace(facesROI,:);
                    obj.curve.(curve).normVertexFace = curveData.(curveType).normVertexFace(facesROI,:); % normalised
                    obj.curve.(curve).RGBnormVertexFace = curveData.(curveType).RGBnormVertexFace(facesROI,:); % normalised RGB
                    % Curvature range (vertices)
                    [ascendCurve, ascendCurveIdx] = sort(obj.curve.(curve).vertex);
                    [~, curveRange(2,1)] = max(ascendCurve);
                    curveRange(1,1) = curveRange(2,1) - round((rangePercent/100) * size(obj.curve.(curve).vertex,1));
                    % Convert local ROI vertex indices to global STL vertex indices
                    localToGlobalIdx = find(verticesROI);
                    globalSortedIdx = localToGlobalIdx(ascendCurveIdx);
                    obj.curve.(curve).rangeVertexIdx = sort(globalSortedIdx(curveRange(1):curveRange(2),1));
            end

            disp(['landmark region with curve: pelvis ',num2str(pelvisNum), ', landmark: ', landmark])

        end

        %% Extract closed areas
        % Finds faces around top curvature vertices and separates them into connected landmark areas
        function obj = closedArea(obj, pelvisNum, landmark, curve, stlData)

            facesAll = stlData.ConnectivityList;

            % Faces inside ROI
            roiFacesIdx = obj.roi.facesROIidx;        % global face row indices
            roiFaces = facesAll(roiFacesIdx, :);      % global vertex indices

            % Top curvature vertices from extractCurve
            if isfield(obj.curve.(curve), 'rangeVertexIdx')
                curveRangeVertices = obj.curve.(curve).rangeVertexIdx(:);
            elseif isfield(obj.curve.(curve), 'rangeFaceVertexIdx')
                curveRangeVertices = obj.curve.(curve).rangeFaceVertexIdx(:);
            end
            % Find faces that belong to the top curvature vertex range
            % Face is selected if at least one of its vertices is a top curvature vertex.
            candidateFaceLog = any(ismember(roiFaces, curveRangeVertices), 2);
            candidateFacesIdx = roiFacesIdx(candidateFaceLog);
            candidateFaces = facesAll(candidateFacesIdx, :);
            candidateVerticesIdx = unique(candidateFaces(:));
            if isempty(candidateFaces)
                warning('No candidate faces found: pelvis %d, landmark %s', pelvisNum, landmark);
                return;
            end

            % Determine connected areas: faces are connected if they share at least one two
            nFaces = size(candidateFaces, 1);
            faceComponent = zeros(nFaces, 1);
            componentCounter = 0;
            for f = 1:nFaces
                % Face already assigned to a component
                if faceComponent(f) ~= 0
                    continue;
                end
                componentCounter = componentCounter + 1;
                % Start new component
                stack = f;
                faceComponent(f) = componentCounter;
                while ~isempty(stack)
                    currentFace = stack(end);
                    stack(end) = [];
                    currentVertices = candidateFaces(currentFace, :);
                    % Find all faces that share at least two vertex
                    connectedLog = sum(ismember(candidateFaces, currentVertices), 2) >= 2; 
                    %with one shared vertex: connectedLog = any(ismember(candidateFaces, currentVertices), 2);
                    % Only faces not assigned yet
                    newFaces = find(connectedLog & faceComponent == 0);
                    faceComponent(newFaces) = componentCounter;
                    stack = [stack; newFaces]; 
                end
            end
            closedVertices = cell(1, componentCounter);
            closedFacesIdx = cell(1, componentCounter);
            closedFaces = cell(1, componentCounter);

            for c = 1:componentCounter
                componentFaceLog = faceComponent == c;
                closedFacesIdx{1, c} = candidateFacesIdx(componentFaceLog);
                closedFaces{1, c} = facesAll(closedFacesIdx{1, c}, :);
                closedVertices{1, c} = unique(closedFaces{1, c}(:));
            end

            % Store
            obj.area.(curve).candidateFacesIdx = candidateFacesIdx;
            obj.area.(curve).candidateFaces = candidateFaces;
            obj.area.(curve).candidateVerticesIdx = candidateVerticesIdx;
            obj.area.(curve).faceComponent = faceComponent;
            obj.area.(curve).closedVertices = closedVertices;
            obj.area.(curve).closedFacesIdx = closedFacesIdx;
            obj.area.(curve).closedFaces = closedFaces;

            fprintf('landmark closed areas extracted: pelvis %d, landmark: %s, areas: %d\n', ...
                pelvisNum, landmark, componentCounter);

        end

        %% Select landmark area
        function obj = selectArea(obj, pelvisNum, landmark, curve)

            % Get closed areas
            closedVertices = obj.area.(curve).closedVertices;
            closedFacesIdx = obj.area.(curve).closedFacesIdx;
            closedFaces = obj.area.(curve).closedFaces;
            nAreas = numel(closedVertices);
            if nAreas == 0
                warning('No closed areas found: pelvis %d, landmark %s', pelvisNum, landmark);
                return;
            end

            % Calculate area size criterion: number of vertices per connected area (mesh with equal edge length)
            sizeArea = zeros(1, nAreas);
            for a = 1:nAreas
                sizeArea(1, a) = numel(closedVertices{1, a});
            end
            maxSizeArea = max(sizeArea);
            rangeSizeArea = round(0.7 * maxSizeArea);
            selectedAreaIdx = find(sizeArea >= rangeSizeArea);

            % Calculate mean curvature for selected areas
            meanCurve = zeros(1, numel(selectedAreaIdx));
            for a = 1:numel(selectedAreaIdx)
                areaIdx = selectedAreaIdx(a);
                % Vertex-based curvature
                if isfield(obj.curve.(curve), 'vertex')
                    curveValuesROI = obj.curve.(curve).vertex(:);
                    roiVerticesIdx = obj.roi.verticesROIidx(:);
                    areaVertices = closedVertices{1, areaIdx};
                    [isInROI, localVertexIdx] = ismember(areaVertices, roiVerticesIdx);
                    localVertexIdx = localVertexIdx(isInROI);
                    if isempty(localVertexIdx)
                        meanCurve(1, a) = NaN;
                    else
                        meanCurve(1, a) = mean(curveValuesROI(localVertexIdx), 'omitnan');
                    end
                % Face-based curvature
                elseif isfield(obj.curve.(curve), 'face')
                    curveValuesFaceROI = obj.curve.(curve).face(:);
                    roiFacesIdx = obj.roi.facesROIidx(:);
                    areaFacesIdx = closedFacesIdx{1, areaIdx};
                    [isInROI, localFaceIdx] = ismember(areaFacesIdx, roiFacesIdx);
                    localFaceIdx = localFaceIdx(isInROI);
                    if isempty(localFaceIdx)
                        meanCurve(1, a) = NaN;
                    else
                        meanCurve(1, a) = mean(curveValuesFaceROI(localFaceIdx), 'omitnan');
                    end
                else
                    error('No vertex or face curvature found for curveType "%s".', curve);
                end
            end

            % Select area with maximum mean curvature
            [~, bestLocalIdx] = max(meanCurve);
            selectedComponent = selectedAreaIdx(bestLocalIdx);
            selectionVertices = closedVertices{1, selectedComponent};
            selectedFacesIdx = closedFacesIdx{1, selectedComponent};
            selectedFaces = closedFaces{1, selectedComponent};

            % Store results
            obj.area.(curve).sizeAreaVertices = sizeArea;
            obj.area.(curve).selectedAreaIdx = selectedAreaIdx;
            obj.area.(curve).meanCurveSelectedAreas = meanCurve;
            obj.area.(curve).selectedComponent = selectedComponent;
            obj.area.(curve).selectionVertices = selectionVertices;
            obj.area.(curve).selectedFacesIdx = selectedFacesIdx;
            obj.area.(curve).selectedFaces = selectedFaces;

            disp(['landmark area selected: pelvis ', num2str(pelvisNum), ', landmark: ', char(landmark)])

        end

        %% Landmark point
        function obj = lmPoint(obj, pelvisNum, landmark, curve, stlData)

            % Basic data
            vertices = stlData.Points;
            selectionVertices = obj.area.(curve).selectionVertices(:);
            selectedFaces = obj.area.(curve).selectedFaces;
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
            obj.area.(curve).selectedFaceArea = selectedFaceArea;
            obj.area.(curve).selectedFaceCentre = selectedFaceCentre;
            obj.area.(curve).lmArea = lmArea;
            obj.area.(curve).centroid_LMarea = centroid_LMarea;
            obj.lm.(curve).lmPoint = landmarkPoint;

            disp(['landmark defined: pelvis ', num2str(pelvisNum), ', landmark: ', char(landmark)])

        end

    end

 end

{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |phlox/ |touch-control/ |pointed-prompt/ |alerts.calcit/ |respo-cirru-editor/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |calcit-http/
      :type-slots $ {}
  :files $ {}
    'app.analyze $ %{} 'FileEntry
      :defs $ {}
        'ImportNode $ %{} 'CodeEntry
          :doc "|Textual namespace-import tokens and nested lists, including legacy tags."
          :code $ quote $ defunion ImportNode String Tag (List ImportNode)
          :examples $ []
          :schema $ quote UnionDef
        'analyze-deps $ %{} 'CodeEntry
          :doc "|对已载入的 Struct 文件/定义检查代码 List，按文件与定义键直接累积依赖图；保留原依赖三元组的类别 Tag，不将异构三元组伪装为 List<String>。"
          :code $ quote $ defn analyze-deps (files)
            let
                imports $ filter-map-kv files $ fn (ns file)
                  fn-type $ Fn String schema/FileEntry $ ->
                    MapEntryDecision String $ Map Tag $ Map String String
                  MapEntryDecision :keep ns $ parse-import-dict $ :code (:ns file)
                initial $ assert-type ({})
                  Map (List String)
                    List $ Tuple String String Tag
              &map:fold-kv files initial $ fn (all ns file)
                fn-type $ Fn
                  Map (List String)
                    List $ Tuple String String Tag
                  , String schema/FileEntry $ ->
                    Map (List String)
                      List $ Tuple String String Tag
                let
                    defs $ :defs file
                    ns-imports $ .unwrap $ get imports ns
                  &map:fold-kv defs all $ fn (acc def-name entry)
                    fn-type $ Fn
                      Map (List String)
                        List $ Tuple String String Tag
                      , String schema/CodeEntry $ ->
                        Map (List String)
                          List $ Tuple String String Tag
                    let
                        code $ :code entry
                      assoc acc ([] ns def-name)
                        lookup-body-deps (slice code 2) ns-imports ns def-name $ keys defs
          :examples $ []
          :schema $ quote $ Fn (Map String schema/FileEntry)
            -> $ Map (List String)
              List $ Tuple String String Tag
          :tests $ [] $ %{} 'TestEntry (:name |loaded-snapshot-dependencies-and-navigation)
            :code $ quote $ let
                loaded $ app.fetch/transform-cirru-quoted "|{} $ :files $ {}\n  |app.demo $ %{} :FileEntry\n    :ns $ %{} :CodeEntry\n      :code $ quote $ ns app.demo $ :require (app.other :as other) (lib.core :refer $ external)\n    :defs $ {}\n      |main $ %{} :CodeEntry\n        :code $ quote $ defn main () (helper) (external)\n      |helper $ %{} :CodeEntry\n        :code $ quote $ defn helper () |ok"
                files $ :files loaded
                graph $ analyze-deps files
                deps $ .unwrap $ get graph ([] |app.demo |main)
                main-path $ assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
              assert= true $ includes? deps $ decode-map-as ([] |app.demo |helper :file) (Tuple String String Tag)
              assert= true $ includes? deps $ decode-map-as ([] |lib.core |external :def) (Tuple String String Tag)
              assert=
                Some $ assert-type ([] |app.demo :defs |helper) (List schema/DefinitionPathPart)
                lookup-target-def |helper files main-path |app
              assert=
                Some $ assert-type ([] |app.other :defs |entry) (List schema/DefinitionPathPart)
                lookup-target-def |other/entry files main-path |app
              assert= None $ lookup-target-def |missing files main-path |app
        'dependency-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dependency-key (dependency)
            let[] (namespace name _kind) dependency $ [] namespace name
          :examples $ []
          :schema $ quote $ Fn (Tuple String String Tag)
            -> $ List String
        'digit-pattern $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn digit-pattern () (calcit.js/new js/RegExp |^\d$)
          :examples $ []
          :schema $ quote $ Fn (-> JsObject) (:features :js-ffi)
        'flatten $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn flatten (xs)
            match xs
              (String token) ([] token)
              (List children) (mapcat children flatten)
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ List String
        'lookup-body-deps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn lookup-body-deps (body imports-dict ns def-name def-names)
            let
                defs-imports $
                  get imports-dict :defs
                  , .unwrap-or $ {}
                npm-defs $
                  get imports-dict :npm-defs
                  , .unwrap-or $ {}
                npm-defaults $
                  get imports-dict :npm-defaults
                  , .unwrap-or $ {}
                namespaces $
                  get imports-dict :namespaces
                  , .unwrap-or $ {}
                npm-namespaces $
                  get imports-dict :npm-namespaces
                  , .unwrap-or $ {}
              -> body flatten
                filter $ fn (token)
                  if (= token |) false $ let
                      c $
                        nth token 0
                        , .unwrap-or |
                    not $ or (= |: c) (= "|\"" c) (= |' c) (= |. c) (= |; c) (= token def-name) (= token |true) (= token |false) (= token |nil) (includes? |0123456789| token)
                map strip-at
                , distinct $ mapcat $ fn (token)
                  fn-type $ Fn String $ ->
                    List $ Tuple String String Tag
                  cond
                      = token def-name
                      []
                    (contains? def-names token)
                      [] $ [] ns token :file
                    (contains? defs-imports token)
                      [] $ []
                          get defs-imports token
                          , .unwrap-or |
                        , token :def
                    (contains? npm-defs token)
                      [] $ []
                          get npm-defs token
                          , .unwrap-or |
                        , token :npm-def
                    (contains? npm-defaults token)
                      [] $ []
                          get npm-defaults token
                          , .unwrap-or |
                        , token :npm-default
                    (and (not= ((get token 0) .unwrap-or |) |/) (includes? token |/))
                      let
                          pieces $ split token |/
                          ns-alias $
                            first pieces
                            , .unwrap-or |
                          def-part $
                            nth pieces 1
                            , .unwrap-or |
                        cond
                            contains? namespaces ns-alias
                            [] $ []
                                get namespaces ns-alias
                                , .unwrap-or |
                              , def-part :ns-def
                          (contains? npm-namespaces ns-alias)
                            [] $ []
                                get npm-namespaces ns-alias
                                , .unwrap-or |
                              , def-part :npm-ns-def
                          true $ []
                    true $ []
          :examples $ []
          :schema $ quote $ Fn (List CirruNode)
            Map Tag $ Map String String
            , String String (Set String)
              -> $ List $ Tuple String String Tag
        'lookup-dependants $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn lookup-dependants (deps-dict)
            filter-map-kv deps-dict $ fn (entry _deps)
              MapEntryDecision :keep entry $ keys $ filter-map-kv deps-dict
                fn (candidate deps)
                  if
                    any? deps $ fn (piece)
                      and
                        = (nth piece 0) (nth entry 0)
                        = (nth piece 1) (nth entry 1)
                    MapEntryDecision :keep candidate deps
                    MapEntryDecision :drop
          :examples $ []
          :schema $ quote $ Fn
            Map (List String)
              List $ List String
            -> $ Map (List String)
              Set $ List String
          :tests $ [] $ %{} 'TestEntry (:name |finds-reverse-dependencies)
            :code $ quote $ let
                a $ [] |app |a
                b $ [] |app |b
                c $ [] |app |c
                graph $ {}
                    [] |app |a
                    [] $ [] |app |b |extra
                  ([] |app |b) ([])
                  ([] |app |c)
                    [] ([] |app |b) ([] |app |b)
                result $ lookup-dependants graph
              assert=
                Some $ keys $ {} (a true) (c true)
                get result b
              assert=
                Some $ keys $ {}
                get result a
              assert= None $ get result $ [] |missing |entry
        'lookup-target-def $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn lookup-target-def (token files def-path pkg)
            let
                ns $ match (first def-path)
                  (:some p0) (schema/path-part-string p0)
                  (:none) |
                file $ .unwrap $ get files ns
                file-defs $ :defs file
                imports-form $ :code $ :ns file
                dict $ parse-import-dict imports-form
                namespaces $ .unwrap $ get dict :namespaces
                referred $ .unwrap $ get dict :defs
              if (contains? file-defs token)
                Some $ assert-type ([] ns :defs token) (List schema/DefinitionPathPart)
                match (get referred token)
                  (:some target-ns)
                    if (starts-with? target-ns pkg)
                      Some $ assert-type ([] target-ns :defs token) (List schema/DefinitionPathPart)
                      , None
                  (:none)
                    if
                      and
                        not= |/ $ .unwrap-or (get token 0) |
                        includes? token |/
                      let
                          pieces $ split token |/
                          ns-part $ .unwrap-or (get pieces 0) |
                          def-part $ .unwrap-or (get pieces 1) |
                        match (get namespaces ns-part)
                          (:some target-ns)
                            if (starts-with? target-ns pkg)
                              Some $ assert-type ([] target-ns :defs def-part) (List schema/DefinitionPathPart)
                              , None
                          (:none) None
                      , None
          :examples $ []
          :schema $ quote $ Fn String (Map String schema/FileEntry) (List schema/DefinitionPathPart) String
            -> $ Option $ List schema/DefinitionPathPart
          :tests $ [] $ %{} 'TestEntry (:name |referred-navigation)
            :code $ quote $ let
                loaded $ app.fetch/transform-cirru-quoted "|{} $ :files $ {}\n  |app.demo $ %{} :FileEntry\n    :ns $ %{} :CodeEntry\n      :code $ quote $ ns app.demo $ :require (app.other :refer $ helper)\n    :defs $ {}"
                files $ :files loaded
                main-path $ assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
              assert=
                Some $ assert-type ([] |app.other :defs |helper) (List schema/DefinitionPathPart)
                lookup-target-def |helper files main-path |app
        'parse-import-dict $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-import-dict (ns-form)
            let
                rules $ rest $ decode-map-as
                  .unwrap-or (nth ns-form 2) ([])
                  List ImportNode
                initial $ decode-map-as
                  {}
                    :namespaces $ {}
                    :defs $ {}
                    :npm-defaults $ {}
                    :npm-defs $ {}
                    :npm-namespaces $ {}
                  Map Tag $ Map String String
              foldl rules initial $ fn (dict raw-rule)
                fn-type $ Fn
                  Map Tag $ Map String String
                  , ImportNode $ ->
                    Map Tag $ Map String String
                let
                    rule $ regularize-rule $ decode-map-as raw-rule (List ImportNode)
                    target $ decode-map-as
                      .unwrap $ get rule 0
                      , 'String
                    method $ decode-map-as
                      .unwrap $ get rule 1
                      , 'String
                    npm? $ starts-with? target "|\""
                  match method
                    |:as $ let
                        category $ if npm? :npm-namespaces :namespaces
                        alias $ decode-map-as
                          .unwrap $ get rule 2
                          , 'String
                        previous $ .unwrap $ get dict category
                      assoc dict category $ assoc previous alias target
                    |:refer $ let
                        names $ decode-map-as
                          .unwrap $ get rule 2
                          List String
                        category $ if npm? :npm-defs :defs
                        previous $ .unwrap $ get dict category
                      assoc dict category $ foldl names previous $ fn (entries name)
                        fn-type $ Fn (Map String String) String $ -> (Map String String)
                        assoc entries name target
                    |:default $ let
                        alias $ decode-map-as
                          .unwrap $ get rule 2
                          , 'String
                        previous $ .unwrap $ get dict :npm-defaults
                      assoc dict :npm-defaults $ assoc previous alias target
                    _ $ raise $ str "|unknown rule: " method
          :examples $ []
          :schema $ quote $ Fn (List ImportNode)
            -> $ Map Tag $ Map String String
          :tests $ [] $ %{} 'TestEntry (:name |preserves-namespace-and-npm-imports)
            :code $ quote $ let
                imports $ parse-import-dict $ [] |ns |app.main
                  [] |:require
                    [] |[] |respo.core |:refer $ [] |[] |render!
                    [] |respo.cursor |:as |cursor
                    [] "|\"bottom-tip" |:default |hud!
              assert= (Some |respo.core)
                get
                  .unwrap $ get imports :defs
                  , |render!
              assert= (Some |respo.cursor)
                get
                  .unwrap $ get imports :namespaces
                  , |cursor
              assert= (Some "|\"bottom-tip")
                get
                  .unwrap $ get imports :npm-defaults
                  , |hud!
        'regularize-rule $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn regularize-rule (rule)
            -> rule
              filter $ fn (item)
                fn-type $ Fn ImportNode $ -> Bool
                match item
                  (String token) (not= token |[])
                  (Tag _) true
                  (List _) true
              map $ fn (item)
                fn-type $ Fn ImportNode $ -> ImportNode
                match item
                  (String token) token
                  (Tag token) token
                  (List items) (regularize-rule items)
          :examples $ []
          :schema $ quote $ Fn (List ImportNode)
            -> $ List ImportNode
          :tests $ [] $ %{} 'TestEntry (:name |drops-only-legacy-list-markers)
            :code $ quote $ assert=
              [] |respo.core :refer $ [] |render!
              regularize-rule $ [] |[] |respo.core :refer $ [] |[] |render!
        'strip-at $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn strip-at (token)
            if
              = |@ $
                nth token 0
                , .unwrap-or |
              &str:slice token 1
              , token
          :examples $ []
          :schema $ quote $ Fn String (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.analyze
          :require $ app.schema :as schema
    'app.comp.call-tree $ %{} 'FileEntry
      :defs $ {}
        'CallTree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CallTree
            :entry $ List String
            :looped? Bool
            :children $ List app.comp.call-tree/CallTree
            :size Number
          :examples $ []
          :schema $ quote StructDef
        'build-call-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn build-call-tree (deps-tree entry parents)
            let
                looped? $ contains? parents entry
                children $ if looped? ([])
                  foldl
                    .unwrap-or (get deps-tree entry) ([])
                    assert-type ([]) (List CallTree)
                    fn (acc dependency)
                      fn-type $ Fn (List CallTree) (Tuple String String Tag)
                        -> $ List CallTree
                      let
                          child-entry $ dependency-key dependency
                        if (contains? deps-tree child-entry)
                          conj acc $ build-call-tree deps-tree child-entry $ include parents entry
                          , acc
              CallTree :entry entry :looped? looped? :children children :size $ count-tree children
          :examples $ []
          :schema $ quote $ Fn
            Map (List String)
              List $ Tuple String String Tag
            List String
            Set $ List String
            -> CallTree
          :tests $ [] $ %{} 'TestEntry (:name |keeps-cycle-marker-and-skips-external-nodes)
            :code $ quote $ let
                graph $ decode-map-as
                  {}
                      [] |app.main |a
                      [] ([] |app.main |b :file) ([] |external.lib |x :def)
                    ([] |app.main |b)
                      [] $ [] |app.main |a :file
                  Map (List String)
                    List $ Tuple String String Tag
                tree $ build-call-tree graph ([] |app.main |a) (#{})
                branch $ .unwrap $ .first (tree :children)
                cycle $ .unwrap $ .first (branch :children)
              assert= 3 $ tree :size
              assert= 1 $ .len $ tree :children
              assert= true $ cycle :looped?
              assert= ([]) (cycle :children)
        'comp-call-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-call-tree (states deps-tree router pkg)
            let
                cursor $ phlox.util/prop-cursor states
                default-pos $ assert-type ([] 600 200) (List phlox.schema/PhloxPropValue)
                default-state $ assert-type
                  {} (:spin-pos default-pos) (:spin 0)
                  Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
                state $ phlox.util/prop-map-or states :data default-state
                spin $ match (get state :spin)
                  (:some v)
                    match v
                      (Number n) n
                      _ 0
                  (:none) 0
                spin-pos $ match (get state :spin-pos)
                  (:some v) v
                  (:none) default-pos
                call-tree $ build-call-tree deps-tree router $ #{}
              container ({})
                comp-sector call-tree 40 spin (* 2 &PI) 0
                comp-spin-slider (>> states :c)
                  {} (:unit 0.4) (:label |spin) (:fraction 1) (:position spin-pos) (:value spin)
                    :on-change $ fn (value d!)
                      fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :spin value
                    :on-move $ fn (pos d!)
                      fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :spin-pos pos
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
            Map (List String)
              List $ Tuple String String Tag
            List String
            , String (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-sector $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-sector (call-tree radius start-radian radian-size idx)
            let
                children $ call-tree :children
                tree-size $ call-tree :size
                entry $ call-tree :entry
                thickness $ + 10 (pow radius 0.7)
                  * 2 $ count children
              container ({})
                create-list :container ({})
                  map-indexed
                    loop
                        acc $ assert-type ([]) (List phlox.schema/PhloxElement)
                        xs children
                        a0 start-radian
                      match (destruct-list xs)
                        (:none) acc
                        (:some x0 xss)
                          let
                              delta $ * (- radian-size 0.01)
                                / (x0 :size) tree-size
                            recur
                              conj acc $ let
                                  index $ count acc
                                comp-sector x0 (+ radius thickness 20) a0 delta index
                              , xss $ + a0 delta
                    fn (index sector)
                      fn-type $ Fn Number phlox.schema/PhloxElement $ -> (Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild)
                      assert-type ([] index sector) (Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild)
                comp-sector-curve radius start-radian radian-size
                  hslx
                    let
                        hue $ + radius $ * idx 77
                      - hue $ * 360 $ floor (/ hue 360)
                    , 100 50
                  , thickness
                text $ {}
                  :text $
                    nth entry 1
                    , .unwrap-or |
                  :position $ []
                    * radius $ cos start-radian
                    * radius $ sin start-radian
                  :style $ {} (:fill 0xffffff) (:font-size 10) (:font-family |Hind)
                  :rotation start-radian
          :examples $ []
          :schema $ quote $ Fn CallTree Number Number Number Number (-> phlox.schema/PhloxElement) (:features :js-ffi)
        'comp-sector-curve $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-sector-curve (radius start-radian radian-size color thickness)
            let
                r-extend $ + radius thickness
                start $ []
                  * radius $ cos start-radian
                  * radius $ sin start-radian
                end $ []
                  * radius $ cos $ + start-radian radian-size
                  * radius $ sin $ + start-radian radian-size
                start-extend $ []
                  * r-extend $ cos start-radian
                  * r-extend $ sin start-radian
                end-extend $ []
                  * r-extend $ cos $ + start-radian radian-size
                  * r-extend $ sin $ + start-radian radian-size
              graphics $ {} $ :ops
                []
                  g :begin-fill $ {} (:color color) (:alpha 0.8)
                  ; g :line-style $ {} (:color color) (:width 1) (:alpha 0.6)
                  g :move-to start
                  g :line-to start-extend
                  ; g :arc-to $ {} (:p1 start-extend) (:p2 end-extend) (:radius r-extend)
                  g :arc $ {}
                    :center $ [] 0 0
                    :radian $ [] start-radian $ + start-radian radian-size
                    :radius r-extend
                  g :line-to end
                  ; g :arc-to $ {} (:p1 end) (:p2 start) (:radius radius)
                  g :arc $ {}
                    :center $ [] 0 0
                    :radian $ [] (+ start-radian radian-size) start-radian
                    :radius radius
                    :anticlockwise? true
                  g :close-path
                  g :end-fill
          :examples $ []
          :schema $ quote $ Fn Number Number Number Number Number (-> phlox.schema/PhloxElement) (:features :js-ffi)
        'count-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn count-tree (children)
            foldl children 1 $ fn (size child)
              + size $ child :size
          :examples $ []
          :schema $ quote $ Fn (List CallTree) (-> Number)
          :tests $ [] $ %{} 'TestEntry (:name |counts-nested-call-nodes)
            :code $ quote $ let
                leaf $ CallTree :entry ([]) :looped? false :children ([]) :size 1
                branch $ CallTree :entry ([]) :looped? false :children ([] leaf) :size 2
              assert= 4 $ count-tree $ [] leaf branch
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.call-tree
          :require
            phlox.core :refer $ defcomp >> hslx hclx hsluvx rect circle text container graphics create-list g polyline
            phlox.comp.button :refer $ comp-button
            app.math :refer $ divide-path multiply-path
            app.config :refer $ leaf-gap leaf-height line-height code-font api-host dot-radius twist-distance
            phlox.complex :as complex
            pointed-prompt.core :refer $ prompt-at!
            app.comp.deps-tree :refer $ comp-deps-tree
            app.analyze :refer $ lookup-target-def strip-at dependency-key
            phlox.util :refer $ measure-text-width!
            app.comp.editor :refer $ comp-editor
            phlox.comp.slider :refer $ comp-spin-slider
    'app.comp.command $ %{} 'FileEntry
      :defs $ {}
        'FetchResponseHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FetchResponseHost (:ok Bool) (:status Number)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'commands $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def commands
            []
              {} (:tip "|add-ns <ns>") (:fill "|add-ns ")
              {} (:tip "|rm-ns <ns>") (:fill "|rm-ns ")
              {} (:tip "|add-def <ns> <def>") (:fill "|add-def ")
              {} (:tip "|rm-def <ns> <def>") (:fill "|rm-def ")
              {} (:tip |load) (:comment "|load data") (:fill |load)
              {} (:tip |save) (:comment "|save all files") (:fill |save)
              {} (:tip "|mv-ns <from> <to>") (:fill "|mv-ns ")
              {} (:tip "|mv-def <from>/<a> <to>/<b>") (:fill "|mv-def ")
              {} (:tip "|pick [off]") (:fill |pick) (:comment "|pick mode on/off")
              {} (:tip |deps-tree) (:fill |deps-tree) (:comment |call)
              {} (:tip |deps-of) (:fill |deps-of) (:comment "|current dependency")
              {} (:tip |call-tree) (:fill |call-tree) (:comment "|sunburst graph of current function")
          :examples $ []
          :schema $ quote $ List (Map Tag String)
        'comp-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-command (states store on-close)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    match v
                      (List xs)
                        foldl xs
                          assert-type ([]) (List respo.schema/CoordKey)
                          fn (acc item)
                            fn-type $ Fn (List respo.schema/CoordKey) respo.schema/StateValue $ -> (List respo.schema/CoordKey)
                            match item
                              (Tag t) (append acc t)
                              (String s) (append acc s)
                              (Number n) (append acc n)
                              _ acc
                      _ $ assert-type ([]) (List respo.schema/CoordKey)
                  (:none)
                    assert-type ([]) (List respo.schema/CoordKey)
                state $ match (get states :data)
                  (:some v)
                    match v
                      (Map m) m
                      _ $ assert-type
                        {} $ :content |
                        , respo.schema/States
                  (:none)
                    assert-type
                      {} $ :content |
                      , respo.schema/States
                content $ match (get state :content)
                  (:some v)
                    match v
                      (String s) s
                      _ |
                  (:none) |
                def-path $ app.schema/current-def-path $ :editor store
                set-box-text! $ fn (v d!)
                  fn-type $ Fn String
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                    :features :io :js-ffi :state
                  let
                      box $ .unwrap $ browser/query-selector |#command-box
                      next $ str (browser/element-value box) v
                    browser/element-set-value! box next
                    browser/element-focus! box
                    d! $ app.schema/Op :states cursor $ assoc state :content next
                  , &unit
                submit! $ fn (d!)
                  fn-type $ Fn
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                    :features :io :js-ffi :state
                  match (parse-command-tokens content)
                    (:some parsed) (run-command parsed store d!)
                    (:none)
                      d! $ app.schema/Op :warn $ str "|invalid command:" content
                  on-close d!
                  , &unit
              [] (effect-focus)
                div
                  {} (:class-name css/column)
                    :style $ {} $ :padding 16
                  div ({})
                    input $ {} (:placeholder |Command...) (:autofocus true) (:id |command-box) (:spellcheck false)
                      :class-name $ str-spaced css/input css-command-box
                      :style $ {} $ :width |100%
                      :value content
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :content (respo.core/event-value e)
                        , &unit
                      :on-keydown $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                          :features :io :js-ffi :state
                        let
                            info $ respo.core/keyboard-info e
                            k $ :key info
                          cond
                              = k |Enter
                              submit! d!
                            (= k |Escape) (on-close d!)
                            true &unit
                        , &unit
                  space-y 16
                  div
                    {} $ :style ui/row-middle
                    button $ {} (:class-name css/button) (:inner-text |Run)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                          :features :io :js-ffi :state
                        submit! d!
                        , &unit
                    space-x 16
                    list->
                      {} $ :style $ {} (:line-height |20px)
                      -> def-path $ map-indexed $ fn (idx piece)
                        let
                            label $ app.schema/path-part-string piece
                          [] idx $ span $ {} (:class-name css-path-tag) (:inner-text label)
                            :on-click $ fn (e d!)
                              fn-type $ Fn respo.schema/RespoEvent
                                Fn app.schema/Op $ -> Unit
                                -> Unit
                                :features :io :js-ffi :state
                              set-box-text! label d!
                              , &unit
                  space-y 8
                  comp-command-tips set-box-text!
          :examples $ []
          :schema $ quote $ Fn respo.schema/States app.schema/Store
            Fn
              Fn app.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-command-tips $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-command-tips (on-select)
            list->
              {} $ :style ui/column
              -> commands $ map-indexed $ fn (idx item)
                let
                    code $ .unwrap-or (get item :code) |
                    desc $ .unwrap-or (get item :desc) |
                  [] idx $ div
                    {} (:class-name css-tip)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                          :features :io :js-ffi :state
                        on-select code d!
                    <> code
                    space-x 16
                    <> desc $ {} $ :color (hsl 0 0 60)
          :examples $ []
          :schema $ quote $ Fn
            Fn String
              Fn app.schema/Op $ -> Unit
              -> Unit
              :features :io :js-ffi :state
            -> respo.schema/Component
        'css-command-box $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-command-box
            {} $ |$0 $ {} (:font-family ui/font-code) (:line-height |40px) (:height |40px)
          :examples $ []
          :schema $ quote String
        'css-path-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-path-tag
            {}
              |$0 $ {} (:font-family ui/font-code) (:display :inline-block) (:white-space :pre-line) (:padding "|0 6px") (:margin-right |4px) (:margin-bottom |4px) (:border-radius |6px) (:cursor :pointer) (:color :white)
                :background-color $ hsl 200 50 70
              |$0:hover $ {} $ :background-color (hsl 200 50 60)
          :examples $ []
          :schema $ quote String
        'css-tip $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-tip
            {}
              |& $ {} (:padding "|2px 8px") (:border-radius |4px) (:opacity 0.8)
                :background-color $ hsl 0 0 90
                :cursor :pointer
              |&:hover $ {} $ :opacity 1
          :examples $ []
          :schema $ quote String
        'effect-focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-focus () (action el at?)
            if (= :mount action)
              .?!select $ .!querySelector el |input
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Effect) (:features :js-ffi)
        'on-save $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-save (files saved-files d!)
            if mocked? (js/alert "|Data is mocked, nothing to save.")
              let
                  content $ persistence/serialize-patch $ persistence/build-patch files saved-files
                ->
                  js/fetch (str api-host |/compact-inc)
                    js-object (:method |PUT) (:body content)
                  .?!then $ fn (response)
                    fn-type $ Fn FetchResponseHost (-> Unit) (:features :io :js-ffi :state)
                    if (response :ok)
                      do
                        d! $ app.schema/Op :files-synced files
                        d! $ app.schema/Op :ok
                      raise $ str "|Save failed: HTTP " $ response :status
                    , &unit
                  .?!catch $ fn (error)
                    fn-type $ Fn JsObject (-> Unit) (:features :io :js-ffi :state)
                    d! $ app.schema/Op :warn $ decode-map-as (js/String error) 'String
                    , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (Map String app.schema/FileEntry) (Map String app.schema/FileEntry)
            Fn app.schema/Op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
        'parse-command-tokens $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-command-tokens (content)
            match (try-parse-cirru-list content)
              (:err _msg) None
              (:ok roots)
                match (first roots)
                  (:none) None
                  (:some first-expr)
                    match first-expr
                      (String _s) None
                      (List xs)
                        Some $ foldl xs
                          assert-type ([]) (List String)
                          fn (acc item)
                            fn-type $ Fn (List String) CirruNode $ -> (List String)
                            match item
                              (String s) (append acc s)
                              (List _) acc
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Option $ List String
        'run-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-command (code store d!)
            let
                p1 $ .unwrap-or (get code 1) |
                maybe-p2 $ get code 2
                p2 $ .unwrap-or maybe-p2 |
                files $ :files store
                cur-target $ fn () $ let
                    def-path $ app.schema/current-def-path $ :editor store
                    ns-part $ match (nth def-path 0)
                      (:some p) (app.schema/path-part-string p)
                      (:none) |
                    def-part $ match (nth def-path 2)
                      (:some p) (app.schema/path-part-string p)
                      (:none) |
                  [] ns-part def-part
              match
                .unwrap-or (first code) |
                |add-ns $ d! $ app.schema/Op :add-ns p1
                |rm-ns $ d! $ app.schema/Op :rm-ns p1
                |add-def $ d! $ app.schema/Op :add-def ([] p1 p2)
                |rm-def $ d! $ app.schema/Op :rm-def ([] p1 p2)
                |mv-ns $ d! $ app.schema/Op :mv-ns ([] p1 p2)
                |mv-def $ d! $ app.schema/Op :mv-def ([] p1 p2)
                |load $ load-files! d! false
                |save $ on-save files (:saved-files store) d!
                |pick $ if (= p1 |off)
                  d! $ app.schema/Op :picker-mode false
                  d! $ app.schema/Op :picker-mode true
                |deps-tree $ do
                  d! $ app.schema/Op :deps-tree $ analyze-deps files
                  d! $ app.schema/Op :router $ app.schema/RouterState :name :deps-tree :data None
                |deps-of $ do
                  d! $ app.schema/Op :deps-tree $ analyze-deps files
                  d! $ app.schema/Op :router $ app.schema/RouterState :name :deps-of :data
                    Some $ if (.some? maybe-p2) ([] p1 p2) (cur-target)
                |call-tree $ do
                  d! $ app.schema/Op :deps-tree $ analyze-deps files
                  d! $ app.schema/Op :router $ app.schema/RouterState :name :call-tree :data
                    Some $ if (.some? maybe-p2) ([] p1 p2) (cur-target)
                _ $ d! $ app.schema/Op :warn (str "|invalid command: " code)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (List String) app.schema/Store
            Fn app.schema/Op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
          :tests $ [] $ %{} 'TestEntry
            :name |commands-dispatch-current-enums-and-selected-target
            :code $ quote $ let
                ops $ ref $ assert-type ([]) (List app.schema/Op)
                capture $ fn (op)
                  fn-type $ Fn app.schema/Op (-> Unit) (:features :state)
                  swap! ops conj op
                  , &unit
                beta-path $ assert-type ([] |app.demo :defs |beta) (List app.schema/DefinitionPathPart)
                store $ assoc app.schema/store :editor $ assoc (:editor app.schema/store) :stack ([] beta-path)
              assert= &unit $ run-command ([] |add-ns |new.ns) store capture
              run-command ([] |mv-def |app.demo/alpha |app.other/beta) store capture
              run-command ([] |pick |off) store capture
              run-command ([] |deps-of |app.demo |alpha) store capture
              run-command ([] |call-tree) store capture
              run-command ([] |unknown) store capture
              assert=
                [] (app.schema/Op :add-ns |new.ns)
                  app.schema/Op :mv-def $ [] |app.demo/alpha |app.other/beta
                  app.schema/Op :picker-mode false
                  app.schema/Op :deps-tree $ {}
                  app.schema/Op :router $ app.schema/RouterState :name :deps-of :data $ Some ([] |app.demo |alpha)
                  app.schema/Op :deps-tree $ {}
                  app.schema/Op :router $ app.schema/RouterState :name :call-tree :data $ Some ([] |app.demo |beta)
                  app.schema/Op :warn $ str "|invalid command: " $ [] |unknown
                , @ops
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.command
          :require (respo-ui.core :as ui)
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input a list->
            respo.comp.space :refer $ space-x space-y
            app.config :refer $ dev? api-host mocked?
            app.widget :as widget
            app.fetch :refer $ load-files!
            app.style :refer $ css-hover-entry
            app.analyze :refer $ analyze-deps
            respo-ui.css :as css
            respo.css :refer $ defstyle
            app.persistence :as persistence
            js-ffi.browser :as browser
    'app.comp.deps-of $ %{} 'FileEntry
      :defs $ {}
        'comp-curves $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-curves (connections)
            graphics $ {} $ :ops
              concat & $ -> connections $ map-indexed
                fn (idx pair)
                  let
                      from $ .unwrap $ nth pair 0
                      p1 $ .unwrap $ nth pair 1
                      p2 $ .unwrap $ nth pair 2
                      to $ .unwrap $ nth pair 3
                    []
                      g :line-style $ {} (:width 2) (:alpha 1)
                        :color $ hclx
                          &number:rem (* 37 idx) 360
                          , 100 60
                      g :move-to from
                      g :bezier-to $ {} (:p1 p1) (:p2 p2) (:to-p to)
          :examples $ []
          :schema $ quote $ Fn
            List $ List $ List Number
            -> phlox.schema/PhloxElement
            :features :js-ffi
        'comp-deps-of $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-deps-of (deps-tree entry pkg)
            if (contains? deps-tree entry)
              let
                  deps $ .unwrap-or (get deps-tree entry) ([])
                  internal-deps $ -> deps $ filter
                    fn (item)
                      starts-with?
                        .unwrap-or
                          nth (dependency-key item) 0
                          , |
                        , pkg
                  dependants $ -> deps-tree
                    &map:filter-kv $ fn (k v)
                      fn-type $ Fn (List String)
                        List $ Tuple String String Tag
                        -> Bool
                      any? v $ fn (piece)
                        = (dependency-key piece) entry
                    keys
                  mid-text $ str
                    .unwrap-or (nth entry 0) |
                    , |/ $ .unwrap-or (nth entry 1) |
                  button-width $ + 16 $ measure-text-width! mid-text 14 "|Josefin Sans"
                  connections $ concat
                    -> dependants &set:to-list $ map-indexed $ fn (idx item)
                      let
                          to $ [] -200 $ + 16
                            * (dec idx) 40
                          p2 $ complex/add to $ [] 100 0
                        [] ([] 0 16) ([] -100 16) p2 to
                    -> internal-deps $ map-indexed $ fn (idx item)
                      let
                          to $ [] 320 $ + 16
                            * (dec idx) 40
                          p2 $ complex/add to $ [] -100 0
                        [] ([] button-width 16)
                          [] (+ 100 button-width) 16
                          , p2 to
                container ({}) (comp-curves connections)
                  comp-button $ {} (:text mid-text)
                    :position $ [] 0 0
                    :align-right? false
                  create-list :container
                    {} $ :position $ [] -200 -40
                    -> dependants &set:to-list $ map-indexed $ fn (idx item)
                      fn-type $ Fn Number (List String)
                        -> $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                        :features :js-ffi :state
                      assert-type
                        [] idx $ comp-button $ {}
                          :text $ str
                            .unwrap-or (nth item 0) |
                            , |/
                              .unwrap-or (nth item 1) |
                              , "|  " $ count
                                .unwrap-or (get deps-tree item) ([])
                          :position $ [] 0 $ * idx 40
                          :align-right? true
                          :on $ {} $ :pointertap
                            fn (e d!)
                              fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                              match e
                                (phlox.schema/PhloxHostObject raw-ev)
                                  if
                                    or
                                      decode-map-as (.-metaKey raw-ev) 'Bool
                                      decode-map-as (.-ctrlKey raw-ev) 'Bool
                                    do
                                      d! :def-path $ assert-type
                                        []
                                          .unwrap $ get item 0
                                          , :defs $ .unwrap $ get item 1
                                        List phlox.schema/PhloxPropValue
                                      d! :router :editor
                                    d! :router $ assert-type
                                      [] :deps-of
                                        .unwrap $ get item 0
                                        .unwrap $ get item 1
                                      List phlox.schema/PhloxPropValue
                                _ &unit
                              , &unit
                        Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                  create-list :container
                    {} $ :position $ [] 320 -40
                    -> internal-deps $ map-indexed $ fn (idx item)
                      fn-type $ Fn Number (Tuple String String Tag)
                        -> $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                        :features :js-ffi :state
                      let
                          key $ dependency-key item
                          label $ str
                            .unwrap-or (nth key 0) |
                            , |/
                              .unwrap-or (nth key 1) |
                              , "|  " $ count
                                .unwrap-or (get deps-tree key) ([])
                        assert-type
                          [] idx $ comp-button $ {} (:text label)
                            :position $ [] 0 $ * idx 40
                            :align-right? false
                            :on $ {} $ :pointertap
                              fn (e d!)
                                fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                                match e
                                  (phlox.schema/PhloxHostObject raw-ev)
                                    if
                                      or
                                        decode-map-as (.-metaKey raw-ev) 'Bool
                                        decode-map-as (.-ctrlKey raw-ev) 'Bool
                                      do
                                        d! :def-path $ assert-type
                                          []
                                            .unwrap $ get key 0
                                            , :defs $ .unwrap $ get key 1
                                          List phlox.schema/PhloxPropValue
                                        d! :router :editor
                                      d! :router $ assert-type
                                        [] :deps-of
                                          .unwrap $ get key 0
                                          .unwrap $ get key 1
                                        List phlox.schema/PhloxPropValue
                                  _ &unit
                                , &unit
                          Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
              text $ {}
                :text $ str "|not found: " entry
                :position $ [] 1 1
                :style $ {} (:fill |red) (:font-size 14) (:font-family |Hind)
          :examples $ []
          :schema $ quote $ Fn
            Map (List String)
              List $ Tuple String String Tag
            List String
            , String (-> phlox.schema/PhloxElement) (:features :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.deps-of
          :require
            phlox.core :refer $ defcomp >> hslx hclx rect circle text container graphics create-list g polyline
            phlox.comp.button :refer $ comp-button
            app.math :refer $ divide-path multiply-path
            app.config :refer $ leaf-gap leaf-height line-height code-font api-host dot-radius twist-distance
            phlox.complex :as complex
            pointed-prompt.core :refer $ prompt-at!
            app.comp.deps-tree :refer $ comp-deps-tree
            app.analyze :refer $ lookup-target-def strip-at dependency-key
            phlox.util :refer $ measure-text-width!
            app.comp.editor :refer $ comp-editor
    'app.comp.deps-tree $ %{} 'FileEntry
      :defs $ {}
        '*defs-layout-stack $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *defs-layout-stack ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number Number)
        '*defs-metrics-states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *defs-metrics-states ({})
          :examples $ []
          :schema $ quote $ Ref
            Map (List String) DefMetrics
        'DefMetrics $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DefMetrics (:depth Number) (:y Number)
            :entry $ List String
            :scoped-defs $ List $ Tuple String String Tag
            :thirdpart-defs $ List $ Tuple String String Tag
          :examples $ []
          :schema $ quote StructDef
        'build-connections $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn build-connections (metrics cached pkg)
            mapcat metrics $ fn (info)
              let
                  base $ expand-layout-xy info
                  scoped $ info :scoped-defs
                mapcat
                  range 0 (count scoped) 1
                  fn (idx)
                    let
                        entry $ .unwrap $ nth scoped idx
                      match
                        get cached $ dependency-key entry
                        (:none) ([])
                        (:some target)
                          if
                            and
                              empty? $ target :scoped-defs
                              <= (target :depth) (info :depth)
                            []
                            [] $ []
                              complex/add base $ []
                                + 8 $ measure-text-width!
                                  str-def-entry (dependency-key entry) pkg
                                  , 14 |Hind
                                + 10 $ * 20 $ inc idx
                              complex/add (expand-layout-xy target) ([] 0 10)
          :examples $ []
          :schema $ quote $ Fn (List DefMetrics)
            Map (List String) DefMetrics
            , String
              -> $ List $ List (List Number)
              :features :js-ffi :state
        'build-defs-metrics $ %{} 'CodeEntry
          :doc "|只以依赖记录的前两个 String 构成缓存键；先缓存节点再递归，循环及共享节点不重复布局。内部和第三方依赖互斥分组，保留原三元组类别。"
          :code $ quote $ defn build-defs-metrics (entry deps-tree depth pkg)
            if
              .some? $ get @*defs-metrics-states entry
              []
              let
                  info $ .unwrap-or (get deps-tree entry) ([])
                  scoped-defs $ filter info $ fn (item)
                    starts-with?
                      .unwrap $ first $ dependency-key item
                      , pkg
                  thirdpart-defs $ filter info $ fn (item)
                    not $ starts-with?
                      .unwrap $ first $ dependency-key item
                      , pkg
                  partial-self $ DefMetrics :depth depth :y
                    new-def-stack-y-of depth $ + 2 $ count scoped-defs
                    , :scoped-defs scoped-defs :thirdpart-defs thirdpart-defs :entry entry
                swap! *defs-metrics-states assoc entry partial-self
                prepend
                  mapcat scoped-defs $ fn (child)
                    build-defs-metrics (dependency-key child) deps-tree (inc depth) pkg
                  , partial-self
          :examples $ []
          :schema $ quote $ Fn (List String)
            Map (List String)
              List $ Tuple String String Tag
            , Number String
              -> $ List DefMetrics
              :features :state
          :tests $ [] $ %{} 'TestEntry
            :name |cycles-share-layout-and-separate-external-dependencies
            :code $ quote $ let
                a $ [] |app.main |a
                b $ [] |app.main |b
                graph $ decode-map-as
                  {}
                      [] |app.main |a
                      [] ([] |app.main |b :file) ([] |external.lib |x :def) ([] |app.main |b :file)
                    ([] |app.main |b)
                      [] $ [] |app.main |a :file
                  Map (List String)
                    List $ Tuple String String Tag
              reset! *defs-layout-stack $ {}
              reset! *defs-metrics-states $ {}
              let
                  nodes $ build-defs-metrics a graph 0 |app
                  root $ .unwrap $ get @*defs-metrics-states a
                  scoped $ root :scoped-defs
                  external $ root :thirdpart-defs
                assert= 2 $ count nodes
                assert= 2 $ count @*defs-metrics-states
                assert= 2 $ count scoped
                assert=
                  [] $ [] |external.lib |x :def
                  , external
                assert= ([] |app.main |b)
                  dependency-key $ .unwrap $ first scoped
              reset! *defs-layout-stack $ {}
              reset! *defs-metrics-states $ {}
        'comp-deps-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-deps-tree (deps-tree init-fn pkg)
            reset! *defs-layout-stack $ {}
            reset! *defs-metrics-states $ {}
            let
                metrics $ build-defs-metrics (split init-fn |/) deps-tree 0 pkg
                connections $ build-connections metrics @*defs-metrics-states pkg
              container ({})
                graphics $ {} $ :ops
                  mapcat
                    range 0 (count connections) 1
                    fn (idx)
                      let
                          pair $ .unwrap $ nth connections idx
                          from $ .unwrap $ nth pair 0
                          to $ .unwrap $ nth pair 1
                        []
                          g :line-style $ {} (:width 2) (:alpha 1)
                            :color $ hclx
                              &number:rem (* 37 idx) 360
                              , 100 60
                          g :move-to from
                          g :bezier-to $ {}
                            :p1 $ complex/add from $ [] 50 0
                            :p2 $ complex/minus to $ [] 50 0
                            :to-p to
                create-list :container ({})
                  map-indexed metrics $ fn (idx info)
                    fn-type $ Fn Number DefMetrics
                      -> $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                      :features :js-ffi :state
                    let
                        position $ expand-layout-xy info
                        label $ str-def-entry (info :entry) pkg
                      assert-type
                        [] idx $ container ({})
                          rect $ {} (:position position)
                            :size $ [] (measure-text-width! label 14 |Hind) 20
                            :fill $ hslx 0 0 20
                          text $ {} (:text label)
                            :position $ complex/add position $ [] 4 0
                            :style $ {} (:font-size 14) (:font-family |Hind)
                              :fill $ hslx 0 0 80
                          create-list :container ({})
                            map-indexed (info :scoped-defs)
                              fn (sub-idx entry)
                                fn-type $ Fn Number (Tuple String String Tag)
                                  -> $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                                  :features :js-ffi :state
                                let
                                    key $ dependency-key entry
                                    sub-label $ str-def-entry key pkg
                                    offset $ [] 0 $ * 20 (inc sub-idx)
                                  assert-type
                                    [] sub-idx $ container ({})
                                      rect $ {} (:alpha 0.3)
                                        :position $ complex/add position offset
                                        :size $ []
                                          + 8 $ measure-text-width! sub-label 14 |Hind
                                          , 20
                                        :fill $ hslx 0 0 20
                                        :on $ {} $ :pointertap
                                          fn (event d!)
                                            fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                                            match event
                                              (phlox.schema/PhloxHostObject raw-ev)
                                                when
                                                  decode-map-as (.-metaKey raw-ev) 'Bool
                                                  d! :router :editor
                                                  d! :def-path $ assert-type
                                                    []
                                                      .unwrap $ nth key 0
                                                      , :defs $ .unwrap $ nth key 1
                                                    List phlox.schema/PhloxPropValue
                                              _ &unit
                                            , &unit
                                      text $ {} (:text sub-label)
                                        :position $ complex/add position $ [] 4
                                          * 20 $ inc sub-idx
                                        :style $ {} (:font-size 14) (:font-family |Hind)
                                          :fill $ hslx 180 30 40
                                    Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                        Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
          :examples $ []
          :schema $ quote $ Fn
            Map (List String)
              List $ Tuple String String Tag
            , String String (-> phlox.schema/PhloxElement) (:features :js-ffi :state)
        'expand-layout-xy $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn expand-layout-xy (info)
            let
                depth $ info :depth
                y $ info :y
                max-y $ get-def-stack-y-of depth
              [] (* 320 depth)
                * 20 $ - y $ * 0.4 max-y
          :examples $ []
          :schema $ quote $ Fn DefMetrics
            -> $ List Number
            :features :state
        'get-def-stack-y-of $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-def-stack-y-of (depth)
            .unwrap-or (get @*defs-layout-stack depth) 0
          :examples $ []
          :schema $ quote $ Fn Number (-> Number) (:features :state)
        'new-def-stack-y-of $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn new-def-stack-y-of (depth size)
            let
                previous $ .unwrap-or (get @*defs-layout-stack depth) 0
              swap! *defs-layout-stack assoc depth $ + previous size
              , previous
          :examples $ []
          :schema $ quote $ Fn Number Number (-> Number) (:features :state)
          :tests $ [] $ %{} 'TestEntry (:name |accumulates-layout-with-numeric-default)
            :code $ quote $ do
              reset! *defs-layout-stack $ {}
              assert= 0 $ get-def-stack-y-of 2
              assert= 0 $ new-def-stack-y-of 2 3
              assert= 3 $ new-def-stack-y-of 2 4
              assert= 7 $ get-def-stack-y-of 2
              assert= ([] 320 60)
                expand-layout-xy $ %{} DefMetrics (:depth 1) (:y 3)
                  :entry $ [] |app.main |a
                  :scoped-defs $ []
                  :thirdpart-defs $ []
              reset! *defs-layout-stack $ {}
        'str-def-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn str-def-entry (pair pkg)
            let[] (ns def-name) pair $ if (starts-with? ns pkg)
              str (strip-prefix ns pkg) |/ def-name
              str ns |/ def-name
          :examples $ []
          :schema $ quote $ Fn (List String) String (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-external-namespace)
            :code $ quote $ do
              assert= |.main/start $ str-def-entry ([] |app.main |start) |app
              assert= |respo.core/render! $ str-def-entry ([] |respo.core |render!) |app
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.deps-tree
          :require
            phlox.core :refer $ defcomp >> hslx hclx rect circle text container graphics create-list g polyline line-segments
            phlox.comp.button :refer $ comp-button
            phlox.comp.drag-point :refer $ comp-drag-point
            phlox.comp.slider :refer $ comp-slider
            app.math :refer $ divide-path multiply-path
            app.config :refer $ leaf-gap leaf-height line-height code-font api-host dot-radius twist-distance
            phlox.complex :as complex
            pointed-prompt.core :refer $ prompt-at!
            phlox.util :refer $ measure-text-width!
            app.analyze :refer $ dependency-key
    'app.comp.editor $ %{} 'FileEntry
      :defs $ {}
        'LayoutInfo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LayoutInfo (:tree phlox.schema/PhloxElement) (:width Number) (:y-stack Number)
            :winding-x $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'RegexHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait RegexHost
            .test $ Fn RegexHost String $ -> Bool
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'all-block? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn all-block? (item)
            every? item $ fn (node)
              match node
                (String _token) false
                (List _children) true
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (-> Bool)
        'base-dot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def base-dot
            {} (:radius dot-radius) (:alpha 1)
              :position $ [] 0 0
          :examples $ []
          :schema $ quote $ Map Tag phlox.schema/PhloxPropValue
        'char-keymap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn char-keymap (key)
            match key (|: |;) (|; |:) (|\ ||) (|| |\) (_ key)
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'cirru->phlox $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn cirru->phlox (node)
            match node
              (String s) s
              (List xs) (map xs cirru->phlox)
          :examples $ []
          :schema $ quote $ Fn CirruNode (-> phlox.schema/PhloxPropValue)
        'comp-editor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-editor (entry focus def-path pkg)
            let
                item $ schema/entry-tree entry
                info $ cond
                    is-linear? item
                    wrap-linear-expr item ([]) focus false
                  (with-linear? item)
                    wrap-expr-with-linear item ([]) focus true false 0
                  true $ wrap-block-expr item ([]) focus
              container
                {} $ :on-keyboard $ {}
                  :down $ fn (raw-e d!)
                    fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    match raw-e
                      (Map e)
                        let
                            ev $ phlox-key-event e
                            key $ :key ev
                            meta? $ :meta? ev
                            body $ .unwrap $ browser/document-body
                            raw-event $ match (get e :event)
                              (:some v)
                                match v
                                  (phlox.schema/PhloxHostObject host-ev)
                                    Some $ browser/keyboard-event-host host-ev
                                  _ None
                              (:none) None
                            target-is-body? $ match raw-event
                              (:some event)
                                match
                                  js-nullish->option $ event :target
                                  (:some target) (identical? body target)
                                  (:none) false
                              (:none) false
                            op-d! $ op->phlox-dispatch d!
                          when (= |Tab key)
                            match raw-event
                              (:some event)
                                do (event .prevent-default!) (event .stop-propagation!) (browser/element-focus! body)
                              (:none) &unit
                          when
                            and
                              not $ and meta? $ = |Tab key
                              , target-is-body?
                            match (schema/code-at-focus item focus)
                              (:none) &unit
                              (:some target)
                                match target
                                  (List _children) (handle-expr-event focus def-path ev op-d!)
                                  (String token) (handle-leaf-event focus def-path token ev op-d!)
                      _ &unit
                    , &unit
                info :tree
          :examples $ []
          :schema $ quote $ Fn schema/CodeEntry (List Number) (List schema/DefinitionPathPart) String (-> phlox.schema/PhloxElement) (:features :js-ffi :state)
        'comp-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-error (ys)
            circle
              {}
                :position $ [] 0 0
                :radius 10
                :fill 0xff0000
              text $ {}
                :text $ format-cirru-edn ys
                :position $ [] 0 0
                :style $ {} (:fill |red) (:font-size 10) (:font-family "|Roboto Mono")
          :examples $ []
          :schema $ quote $ Fn Input (-> phlox.schema/PhloxElement) (:generics Input)
        'dot-props $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dot-props (fill tap)
            {} (:radius dot-radius) (:alpha 1)
              :position $ [] 0 0
              :fill fill
              :on $ {} $ :pointertap tap
          :examples $ []
          :schema $ quote $ Fn Number
            Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
            -> $ Map Tag phlox.schema/PhloxPropValue
        'edit-op->phlox $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edit-op->phlox (op)
            match op
              (:update-token pair)
                let[] (coord tok) pair $ assert-type
                  [] :update-token (nums->phlox coord) tok
                  List phlox.schema/PhloxPropValue
              (:after-token c)
                assert-type
                  [] :after-token $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:fold-node c)
                assert-type
                  [] :fold-node $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:unfold-expression c)
                assert-type
                  [] :unfold-expression $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:unfold-token c)
                assert-type
                  [] :unfold-token $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:before-expression c)
                assert-type
                  [] :before-expression $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:after-expression c)
                assert-type
                  [] :after-expression $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:prepend-expression c)
                assert-type
                  [] :prepend-expression $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:append-expression c)
                assert-type
                  [] :append-expression $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:before-token c)
                assert-type
                  [] :before-token $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:remove-node c)
                assert-type
                  [] :remove-node $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:focus-to c)
                assert-type
                  [] :focus-to $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:node-up c)
                assert-type
                  [] :node-up $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:expression-down c)
                assert-type
                  [] :expression-down $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:node-left c)
                assert-type
                  [] :node-left $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:node-right c)
                assert-type
                  [] :node-right $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:command-copy c)
                assert-type
                  [] :command-copy $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:command-cut c)
                assert-type
                  [] :command-cut $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:command-paste c)
                assert-type
                  [] :command-paste $ nums->phlox c
                  List phlox.schema/PhloxPropValue
              (:tree-reset c)
                assert-type
                  [] :tree-reset $ cirru->phlox c
                  List phlox.schema/PhloxPropValue
              (:duplicate-expression c)
                assert-type
                  [] :duplicate-expression $ nums->phlox c
                  List phlox.schema/PhloxPropValue
          :examples $ []
          :schema $ quote $ Fn cirru-editor.schema/EditOp (-> phlox.schema/PhloxPropValue)
        'event-position $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn event-position (event)
            let
                raw $ .-global event
              if (js-present? raw)
                let
                    point $ unsafe-coerce raw 'phlox.core/PixiVectorHost
                  []
                    decode-map-as (point :x) 'Number
                    decode-map-as (point :y) 'Number
                raise "|Expected a Pixi global point"
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxHostObject
            -> $ List Number
            :features :js-ffi
        'handle-expr-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-expr-event (focus def-path e d!)
            let
                key $ :key e
                meta? $ or (:meta? e) (:ctrl? e)
                shift? $ :shift? e
              cond
                  = |Backspace key
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :remove-node focus
                (= key |ArrowUp)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :node-up focus
                (= key |ArrowLeft)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :node-left focus
                (= key |ArrowRight)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :node-right focus
                (= key |ArrowDown)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :expression-down focus
                (= key |Enter)
                  if meta?
                    if shift?
                      d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :append-expression focus
                      d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :prepend-expression focus
                    if shift?
                      d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :before-expression focus
                      d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :after-expression focus
                (= key "| ")
                  if shift?
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :before-token focus
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :after-token focus
                (= |Tab key)
                  if shift?
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :unfold-expression focus
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :fold-node focus
                (and meta? (= |b key))
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :duplicate-expression focus
                (and meta? (= |c key))
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :command-copy focus
                (and meta? (= |x key))
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :command-cut focus
                (and meta? (= |v key))
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :command-paste focus
                (and meta? (= |e key))
                  d! $ app.schema/Op :def-path $ []
                    schema/path-part-string $ .unwrap $ first def-path
                    , :ns
                true $ do (js/console.log "|unknown event:" e) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (List Number) (List schema/DefinitionPathPart) schema/KeyEvent
            Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'handle-leaf-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-leaf-event (focus def-path token e d!)
            let
                key $ :key e
                code $ :key-code e
                meta? $ or (:meta? e) (:ctrl? e)
                shift? $ :shift? e
              cond
                  = |Backspace key
                  if
                    or meta? $ empty? token
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :remove-node focus
                    d! $ app.schema/Op :call-cirru-edit $ app.schema/update-token-op focus
                      &str:slice token 0 $ dec $ count token
                (and (>= code 65) (<= code 90) (not meta?))
                  d! $ app.schema/Op :call-cirru-edit $ app.schema/update-token-op focus (str token key)
                (= key |ArrowUp)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :node-up focus
                (= key |ArrowLeft)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :node-left focus
                (= key |ArrowRight)
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :node-right focus
                (= key |ArrowDown) (js/console.warn "|unknown keydown")
                (= key |Enter)
                  if shift?
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :before-token focus
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :after-token focus
                (= key "| ")
                  if shift?
                    d! $ app.schema/Op :call-cirru-edit $ app.schema/update-token-op focus (str token "| ")
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :after-token focus
                (= |Tab key)
                  if shift?
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :unfold-token focus
                    d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :fold-node focus
                (= key |d)
                  d! $ app.schema/Op :effect-goto-def $ strip-at token
                (and meta? (= |v key))
                  d! $ app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :command-paste focus
                (and meta? (= |e key))
                  d! $ app.schema/Op :def-path $ []
                    schema/path-part-string $ .unwrap $ first def-path
                    , :ns
                (and (= 1 (count key)) (not meta?))
                  d! $ app.schema/Op :call-cirru-edit $ app.schema/update-token-op focus
                    str token $ char-keymap key
                true $ do (js/console.warn "|unknown event:" e) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (List Number) (List schema/DefinitionPathPart) String schema/KeyEvent
            Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
          :tests $ [] $ %{} 'TestEntry (:name |keyboard-produces-current-enum-operations)
            :code $ quote $ let
                events $ ref $ assert-type ([]) (List schema/Op)
                capture $ fn (operation)
                  fn-type $ Fn schema/Op (-> Unit) (:features :state)
                  swap! events conj operation
                  , &unit
                focus $ [] 1
                path $ assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
              handle-leaf-event focus path |abc
                schema/KeyEvent :key |Enter :key-code 13 :meta? false :ctrl? false :shift? false
                , capture
              handle-expr-event focus path
                schema/KeyEvent :key |Enter :key-code 13 :meta? true :ctrl? false :shift? true
                , capture
              handle-leaf-event focus path |abc
                schema/KeyEvent :key |Backspace :key-code 8 :meta? false :ctrl? false :shift? false
                , capture
              handle-leaf-event focus path |abc
                schema/KeyEvent :key |e :key-code 69 :meta? true :ctrl? false :shift? false
                , capture
              assert=
                []
                  app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :after-token focus
                  app.schema/Op :call-cirru-edit $ cirru-editor.schema/EditOp :append-expression focus
                  app.schema/Op :call-cirru-edit $ app.schema/update-token-op focus |ab
                  app.schema/Op :def-path $ assert-type ([] |app.demo :ns) (List schema/DefinitionPathPart)
                , @events
        'is-linear? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn is-linear? (xs)
            if (.empty? xs) true $ match
              .unwrap $ .first xs
              (String _token)
                recur $ .rest xs
              (List children)
                if
                  = 1 $ .len xs
                  recur children
                  , false
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |keeps-nested-linear-and-block-layout)
            :code $ quote $ do
              assert= true $ is-linear? $ [] |a |b
              assert= true $ is-linear? $ [] ([] |a |b)
              assert= false $ is-linear? $ [] ([] |a) |b
              assert= true $ with-linear? $ [] ([] |a) |b
              assert= true $ all-block? $ [] ([] |a) ([] |b)
        'nums->phlox $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn nums->phlox (xs)
            map xs $ fn (n) (assert-type n phlox.schema/PhloxPropValue)
          :examples $ []
          :schema $ quote $ Fn (List Number)
            -> $ List phlox.schema/PhloxPropValue
        'on-expr-click $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-expr-click (e code coord d!)
            if
              or
                decode-map-as (.-metaKey e) 'Bool
                decode-map-as (.-ctrlKey e) 'Bool
              prompt-with-dispatch! (event-position e)
                {} (:textarea? true)
                  :initial $ app.persistence/format-cirru-doc code
                  :style $ {} $ :font-family code-font
                fn (content)
                  fn-type $ Fn String (-> Unit) (:features :io :js-ffi :state)
                  match (try-parse-cirru-list content)
                    (:ok parsed)
                      match (first parsed)
                        (:some tree)
                          d! $ app.schema/replace-node-op coord tree
                        (:none)
                          d! $ app.schema/Op :warn "|Empty expression; existing code was not changed"
                    (:err msg)
                      d! $ app.schema/Op :warn msg
                  , &unit
              d! $ app.schema/Op :focus-or-pick coord
            , &unit
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxHostObject (List CirruNode) (List Number)
            Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'op->phlox-dispatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn op->phlox-dispatch (d!)
            fn (op)
              fn-type $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
              match op
                (:focus-or-pick coord)
                  d! :focus-or-pick $ nums->phlox coord
                (:warn msg) (d! :warn msg)
                (:effect-goto-def token) (d! :effect-goto-def token)
                (:def-path path)
                  d! :def-path $ map path $ fn (p)
                    match p
                      (String s) (assert-type s phlox.schema/PhloxPropValue)
                      (Tag t) (assert-type t phlox.schema/PhloxPropValue)
                (:cirru-edit-node pair)
                  let[] (coord node) pair $ d! :cirru-edit-node $ assert-type
                    [] (nums->phlox coord) (cirru->phlox node)
                    List phlox.schema/PhloxPropValue
                (:call-cirru-edit edit-op)
                  d! :call-cirru-edit $ edit-op->phlox edit-op
                _ &unit
              , &unit
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxDispatch
            -> $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'pattern-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn pattern-number ()
            js-cast (calcit.js/new js/RegExp "|^-?\\d+(\\.\\d+)?$") app.comp.editor/RegexHost
          :examples $ []
          :schema $ quote $ Fn (-> RegexHost) (:features :js-ffi)
        'phlox-child $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox-child (k node)
            assert-type ([] k node) (Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild)
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxChildKey phlox.schema/PhloxChild
            -> $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
        'phlox-expr-tap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox-expr-tap (code coord)
            fn (e d!)
              fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
              match e
                (phlox.schema/PhloxHostObject raw-ev)
                  on-expr-click raw-ev code coord $ op->phlox-dispatch d!
                _ &unit
              , &unit
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (List Number)
            -> $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
        'phlox-key-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox-key-event (m)
            let
                key $ match (get m :key)
                  (:some v)
                    match v
                      (String s) s
                      _ |
                  (:none) |
                key-code $ match (get m :key-code)
                  (:some v)
                    match v
                      (Number n) n
                      _ 0
                  (:none) 0
                meta? $ match (get m :meta?)
                  (:some v)
                    match v
                      (Bool b) b
                      _ false
                  (:none) false
                ctrl? $ match (get m :ctrl?)
                  (:some v)
                    match v
                      (Bool b) b
                      _ false
                  (:none) false
                shift? $ match (get m :shift?)
                  (:some v)
                    match v
                      (Bool b) b
                      _ false
                  (:none) false
              schema/KeyEvent :key key :key-code key-code :meta? meta? :ctrl? ctrl? :shift? shift?
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (-> schema/KeyEvent)
        'pick-leaf-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn pick-leaf-color (s head?)
            let
                first-char $
                  get s 0
                  , .unwrap-or |
              cond
                  or (= s |true) (= s |false) (= s |nil) (= s |;) (= s |&)
                  hslx 300 100 33
                (= | s) (hslx 190 50 50)
                (= "|\"" first-char) (hslx 70 50 40)
                (= || first-char) (hslx 70 50 40)
                (= |: first-char) (hslx 240 90 74)
                (= |. first-char) (hslx 100 100 70)
                (let ((pattern (pattern-number))) (pattern .test s))
                  hslx 330 100 40
                head? $ hslx 160 70 76
                true $ hslx 190 50 50
          :examples $ []
          :schema $ quote $ Fn String Bool (-> Number) (:features :js-ffi)
        'prompt-with-dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn prompt-with-dispatch! (position options on-submit)
            prompt-at! position options $ fn (content)
              fn-type $ Fn String $ -> Unit
              .?!then (js/Promise.resolve content) on-submit
              , &unit
          :examples $ []
          :schema $ quote $ Fn (List Number) (Map Tag V)
            Fn String (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :generics V
            :features :io :js-ffi :state
        'shape-focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def shape-focus
            circle $ {}
              :radius $ + dot-radius 2
              :position $ [] 0 0
              :line-style $ {} (:width 1)
                :color $ hslx 60 80 80
                :alpha 0.8
          :examples $ []
          :schema $ quote phlox.schema/PhloxElement
        'style-active-line $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-active-line
            {} (:width 2) (:alpha 1)
              :color $ hslx 20 100 70
          :examples $ []
          :schema $ quote $ Map Tag Number
        'style-shadow-line $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-shadow-line
            {} (:width 1) (:alpha 0.7)
              :color $ hslx 200 70 54
          :examples $ []
          :schema $ quote $ Map Tag Number
        'with-linear? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn with-linear? (xs)
            if
              <= (.len xs) 1
              , true $ match
                .unwrap $ .first xs
                (String _token)
                  recur $ .rest xs
                (List children)
                  if (is-linear? children)
                    recur $ .rest xs
                    , false
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (-> Bool)
        'wrap-block-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn wrap-block-expr (xs coord focus)
            loop
                acc $ assert-type ([])
                  List $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                ys xs
                x-position 0
                y-stack 0
                idx 0
                prev-width 0
                winding-x None
                prev-leaf? false
              fn-type $ Fn
                List $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                List CirruNode
                , Number Number Number Number (Option Number) Bool (-> LayoutInfo) (:features :js-ffi)
              if (empty? ys)
                LayoutInfo :tree
                  let
                      focused? $ = coord focus
                    container ({})
                      polyline $ {}
                        :style $ if focused? style-active-line style-shadow-line
                        :position $ [] 0 0
                        :points $ [] ([] 0 0) ([] leaf-gap 0)
                          [] leaf-gap $ * line-height $ &max 0 (dec y-stack)
                      rect $ {} (:angle 45)
                        :size $ [] (* 2 dot-radius) (* 2 dot-radius)
                        :pivot $ [] dot-radius dot-radius
                        :alpha 1
                        :fill $ hslx 120 100 70
                        :on $ {} $ :pointertap (phlox-expr-tap xs coord)
                      if focused? shape-focus $ container $ {}
                      create-list :container ({}) acc
                  , :width x-position :y-stack y-stack :winding-x winding-x
                if
                  and prev-leaf? $ match (first ys)
                    (:some head)
                      match head
                        (String _token) true
                        (List _children) false
                    (:none) false
                  let
                      item $ .unwrap $ first ys
                      next-coord $ conj coord idx
                      info $ wrap-leaf (decode-map-as item 'String) next-coord focus $ = idx 0
                      width $ info :width
                      tree $ info :tree
                      offset $ + x-position leaf-gap
                    recur
                      conj acc $ phlox-child idx $ container
                        {} $ :position $ [] offset
                          * (dec y-stack) line-height
                        , tree
                      rest ys
                      + width offset
                      , y-stack (inc idx) (+ width offset)
                        if (= 0 idx) (info :winding-x) winding-x
                        , true
                  let
                      item $ .unwrap $ first ys
                      next-coord $ conj coord idx
                      info $ match item
                        (String leaf)
                          wrap-leaf leaf next-coord focus $ = idx 0
                        (List children)
                          cond
                              is-linear? children
                              wrap-linear-expr children next-coord focus false
                            (and (with-linear? children) (not (all-block? children)))
                              wrap-expr-with-linear children next-coord focus true false 0
                            true $ wrap-block-expr children next-coord focus
                      width $ info :width
                      tree $ info :tree
                      next-y-stack $ if
                        match (info :winding-x)
                          (:some _) true
                          (:none) false
                        if
                          >
                            .unwrap-or (info :winding-x) 0
                            + leaf-gap prev-width
                          , y-stack $ inc y-stack
                        , y-stack
                    recur
                      conj acc $ phlox-child idx $ container
                        {} $ :position $ [] leaf-gap (* next-y-stack line-height)
                        , tree
                          ; text $ {}
                            :text $ str $ [] prev-width (info :winding-x) width
                            :position $ [] 0 -8
                            :rotation -0.4
                            :style $ {} (:fill |red) (:font-size 8) (:font-family "|Source Code Pro, monospace")
                      rest ys
                      + leaf-gap width
                      + next-y-stack $ info :y-stack
                      inc idx
                      , width
                        if (= 0 idx) (info :winding-x) winding-x
                        match item
                          (String _token) true
                          (List _children) false
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (List Number) (List Number) (-> LayoutInfo) (:features :js-ffi :state)
        'wrap-expr-with-linear $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn wrap-expr-with-linear (xs coord focus parent-winding-okay? smaller? acc-x)
            loop
                acc $ assert-type ([])
                  List $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                ys xs
                x-position leaf-gap
                y-stack 1
                y-stack-max 1
                y-stack-extend-x 0
                idx 0
                winding-okay? parent-winding-okay?
                winding-x None
              fn-type $ Fn
                List $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                List CirruNode
                , Number Number Number Number Number Bool (Option Number) (-> LayoutInfo) (:features :js-ffi)
              if (empty? ys)
                LayoutInfo :tree
                  let
                      focused? $ = coord focus
                    container ({})
                      polyline $ {}
                        :style $ if focused? style-active-line style-shadow-line
                        :position $ [] 0 0
                        :points $ [] ([] 0 0) ([] x-position 0)
                      if smaller?
                        container $ {}
                        circle $ dot-props (hslx 10 60 50) (phlox-expr-tap xs coord)
                      if
                        and focused? $ not smaller?
                        , shape-focus $ container $ {}
                      create-list :container ({}) (reverse acc)
                  , :width x-position :y-stack y-stack-max :winding-x winding-x
                let
                    item $ .unwrap $ first ys
                    next-coord $ conj coord idx
                  match item
                    (String leaf)
                      let
                          info $ wrap-leaf leaf next-coord focus $ = idx 0
                          width $ info :width
                          tree $ info :tree
                        recur
                          conj acc $ phlox-child idx $ container
                            {} $ :position $ [] x-position 0
                            , tree
                          rest ys
                          + x-position width leaf-gap
                          if
                            > (+ x-position width leaf-gap) y-stack-extend-x
                            , 1 y-stack
                          , y-stack-max y-stack-extend-x (inc idx) winding-okay? winding-x
                    (List children)
                      cond
                          and winding-okay? (is-linear? children)
                            not= 1 $ count ys
                          let
                              focused? $ = next-coord focus
                              info $ wrap-linear-expr children next-coord focus true
                              width $ info :width
                            recur
                              conj acc $ phlox-child idx $ container
                                {} $ :position $ [] x-position 0
                                polyline $ {}
                                  :style $ if focused? style-active-line style-shadow-line
                                  :position $ [] 0 0
                                  :points $ [] ([] 0 0)
                                    [] 0 $ * -1 line-height
                                circle $ dot-props (hslx 180 60 40) (phlox-expr-tap children next-coord)
                                if focused? shape-focus $ container $ {}
                                container
                                  {} $ :position $ [] 0 (* -1 line-height)
                                  info :tree
                              rest ys
                              + x-position leaf-gap
                              , y-stack y-stack-max
                                &max y-stack-extend-x $ + x-position $ info :width
                                inc idx
                                , false $ Some x-position
                        (and (is-linear? children) (not= 1 (count ys)))
                          let
                              focused? $ = next-coord focus
                              info $ wrap-linear-expr children next-coord focus true
                              width $ info :width
                            recur
                              conj acc $ phlox-child idx $ container
                                {} $ :position $ [] x-position 0
                                polyline $ {}
                                  :style $ if focused? style-active-line style-shadow-line
                                  :position $ [] 0 0
                                  :points $ [] ([] 0 0)
                                    [] 0 $ * y-stack line-height
                                circle $ dot-props (hslx 160 100 30) (phlox-expr-tap children next-coord)
                                if (= next-coord focus) shape-focus $ container $ {}
                                container
                                  {} $ :position $ [] 0 (* y-stack line-height)
                                  info :tree
                              rest ys
                              + x-position leaf-gap
                              inc y-stack
                              &max y-stack-max $ inc y-stack
                              &max y-stack-extend-x $ + x-position leaf-gap $ info :width
                              inc idx
                              , false winding-x
                        (and (= 1 (count ys)) (and (> y-stack 1) (is-linear? children)))
                          let
                              info $ wrap-linear-expr children next-coord focus false
                              width $ info :width
                            recur
                              conj acc $ phlox-child idx $ container
                                {} $ :position $ [] x-position 0
                                info :tree
                              rest ys
                              + x-position width leaf-gap
                              &max y-stack $ info :y-stack
                              &max y-stack-max $ &max y-stack $ info :y-stack
                              , y-stack-extend-x (inc idx) winding-okay? winding-x
                        (and (= 1 (count ys)) (&= y-stack 1))
                          let
                              info $ cond
                                  is-linear? children
                                  wrap-linear-expr children next-coord focus false
                                (and (with-linear? children) (not (all-block? children)))
                                  wrap-expr-with-linear children next-coord focus winding-okay? false $ + acc-x x-position
                                true $ wrap-block-expr children next-coord focus
                              width $ info :width
                            recur
                              conj acc $ phlox-child idx $ container
                                {} $ :position $ [] x-position 0
                                info :tree
                              rest ys
                              + x-position width leaf-gap
                              &max y-stack $ info :y-stack
                              &max y-stack-max $ &max y-stack $ info :y-stack
                              , y-stack-extend-x (inc idx) winding-okay? $ match winding-x
                                (:some _) winding-x
                                (:none)
                                  match (info :winding-x)
                                    (:some x)
                                      Some $ + x-position x
                                    (:none) None
                        (and (> acc-x twist-distance) (= 1 (count ys)))
                          let
                              info $ cond
                                  and (with-linear? children)
                                    not $ all-block? children
                                  wrap-expr-with-linear children next-coord focus winding-okay? true $ + acc-x x-position $ negate twist-distance
                                true $ wrap-block-expr children next-coord focus
                              width $ info :width
                            recur
                              conj acc $ phlox-child idx $ let
                                  focused? $ = next-coord focus
                                container
                                  {} $ :position $ [] x-position 0
                                  polyline $ {}
                                    :style $ if focused? style-active-line style-shadow-line
                                    :position $ [] 0 0
                                    :points $ [] ([] 0 0)
                                      [] 0 $ * y-stack line-height
                                      [] (negate twist-distance) (* y-stack line-height)
                                      [] (negate twist-distance)
                                        * (inc y-stack) line-height
                                  circle $ dot-props (hslx 300 100 30) (phlox-expr-tap children next-coord)
                                  if focused? shape-focus $ container $ {}
                                  container
                                    {} $ :position $ [] (negate twist-distance)
                                      * (inc y-stack) line-height
                                    info :tree
                              rest ys
                              + x-position width leaf-gap
                              + y-stack (info :y-stack) 1
                              &max y-stack-max $ inc $ + y-stack (info :y-stack)
                              , y-stack-extend-x (inc idx) winding-okay? winding-x
                        (= 1 (count ys))
                          let
                              info $ cond
                                  and (with-linear? children)
                                    not $ all-block? children
                                  wrap-expr-with-linear children next-coord focus winding-okay? true $ + acc-x x-position
                                true $ assoc (wrap-block-expr children next-coord focus) :width 0
                              width $ info :width
                            recur
                              conj acc $ phlox-child idx $ let
                                  focused? $ = next-coord focus
                                container
                                  {} $ :position $ [] x-position 0
                                  polyline $ {}
                                    :style $ if focused? style-active-line style-shadow-line
                                    :position $ [] 0 0
                                    :points $ [] ([] 0 0)
                                      [] 0 $ * y-stack line-height
                                  circle $ dot-props (hslx 300 100 30) (phlox-expr-tap children next-coord)
                                  if focused? shape-focus $ container $ {}
                                  container
                                    {} $ :position $ [] 0 (* y-stack line-height)
                                    info :tree
                              rest ys
                              + x-position width leaf-gap
                              + y-stack $ info :y-stack
                              &max y-stack-max $ + y-stack $ info :y-stack
                              , y-stack-extend-x (inc idx) winding-okay? winding-x
                        true $ LayoutInfo :tree
                          create-list :container ({})
                            conj acc $ phlox-child idx $ comp-error ys
                          , :width x-position :y-stack y-stack :winding-x None
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (List Number) (List Number) Bool Bool Number (-> LayoutInfo) (:features :js-ffi :state)
        'wrap-leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn wrap-leaf (s coord focus head?)
            let
                width $ measure-text-width! s 14 "|Roboto Mono"
                height leaf-height
              LayoutInfo :tree
                container
                  {} $ :position $ [] -4 0
                  rect $ {} (:alpha 0.8)
                    :position $ [] 0 $ * -0.5 height
                    :size $ [] (+ width 8) height
                    :fill $ hslx 190 70 10
                    :line-style $ {} (:width 1) (:alpha 0.2)
                      :color $ hslx 60 80 100
                    :on $ {} $ :pointertap
                      fn (e d!)
                        fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                        match e
                          (phlox.schema/PhloxHostObject raw-ev)
                            if
                              or
                                decode-map-as (.-metaKey raw-ev) 'Bool
                                decode-map-as (.-ctrlKey raw-ev) 'Bool
                              prompt-with-dispatch! (event-position raw-ev)
                                {} (:initial s)
                                  :style $ {} $ :font-family code-font
                                fn (content)
                                  fn-type $ Fn String (-> Unit) (:features :io :js-ffi :state)
                                  (op->phlox-dispatch d!) (app.schema/replace-node-op coord content)
                              (op->phlox-dispatch d!) (app.schema/Op :focus-or-pick coord)
                          _ &unit
                        , &unit
                  if (= coord focus)
                    rect $ {}
                      :position $ [] 0 $ * -0.5 height
                      :size $ [] (+ width 8) height
                      :alpha 0.8
                      :line-style $ {} (:width 1)
                        :color $ hslx 60 80 80
                        :alpha 0.8
                    container $ {}
                  text $ {} (:text s)
                    :position $ [] 4 -8
                    :style $ {}
                      :fill $ pick-leaf-color s head?
                      :font-size 14
                      :font-family "|Roboto Mono"
                , :width width :y-stack 1 :winding-x None
          :examples $ []
          :schema $ quote $ Fn String (List Number) (List Number) Bool (-> LayoutInfo) (:features :js-ffi :state)
        'wrap-linear-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn wrap-linear-expr (xs coord focus smaller?)
            loop
                acc $ assert-type ([])
                  List $ Tuple phlox.schema/PhloxChildKey phlox.schema/PhloxChild
                ys xs
                x-position leaf-gap
                y-stack 1
                idx 0
              if (empty? ys)
                LayoutInfo :tree
                  let
                      focused? $ = coord focus
                    container ({})
                      polyline $ {}
                        :style $ if focused? style-active-line style-shadow-line
                        :position $ [] 0 0
                        :points $ [] ([] 0 0) ([] x-position 0)
                      if smaller?
                        container $ {}
                        circle $ dot-props (hslx 260 80 60) (phlox-expr-tap xs coord)
                      if
                        and focused? $ not smaller?
                        , shape-focus $ container $ {}
                      create-list :container ({}) acc
                  , :width x-position :y-stack y-stack :winding-x None
                let
                    item $ .unwrap $ first ys
                    next-coord $ conj coord idx
                    info $ match item
                      (String leaf)
                        wrap-leaf leaf next-coord focus $ = idx 0
                      (List children)
                        if (is-linear? children) (wrap-linear-expr children next-coord focus false)
                          LayoutInfo :tree (comp-error item) :width 20 :y-stack 1 :winding-x None
                    width $ info :width
                    tree $ info :tree
                  recur
                    conj acc $ phlox-child idx $ container
                      {} $ :position $ [] x-position 0
                      , tree
                    rest ys
                    + x-position width leaf-gap
                    &max y-stack $ info :y-stack
                    inc idx
          :examples $ []
          :schema $ quote $ Fn (List CirruNode) (List Number) (List Number) Bool (-> LayoutInfo) (:features :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.editor
          :require
            phlox.core :refer $ defcomp >> hslx rect circle text container graphics create-list g polyline
            phlox.comp.button :refer $ comp-button
            phlox.comp.drag-point :refer $ comp-drag-point
            phlox.comp.slider :refer $ comp-slider
            app.math :refer $ divide-path multiply-path
            app.config :refer $ leaf-gap leaf-height line-height code-font api-host dot-radius twist-distance
            phlox.complex :as complex
            pointed-prompt.core :refer $ prompt-at!
            app.comp.deps-tree :refer $ comp-deps-tree
            app.analyze :refer $ lookup-target-def strip-at
            phlox.util :refer $ measure-text-width!
            app.schema :as schema
            js-ffi.browser :as browser
    'app.comp.key-event $ %{} 'FileEntry
      :defs $ {}
        'comp-key-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-key-event (on-event)
            [] (effect-listen-keyboard)
              span $ {} $ :on-keydown
                fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                  on-event e d!
          :examples $ []
          :schema $ quote $ Fn
            Fn respo.schema/RespoEvent
              Fn app.schema/Op $ -> Unit
              -> Unit
              :features :io :js-ffi :state
            -> respo.schema/Component
            :features :io :state
        'effect-listen-keyboard $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-listen-keyboard () (action el at?)
            let
                element $ browser/element-host el
                stored $ calcit.js/aget el |_dirtyEventListener
                handler $ if (js-present? stored) (browser/event-listener-host stored)
                  fn (event)
                    fn-type $ Fn browser/EventHost (-> Unit) (:features :js-ffi)
                    let
                        keyboard $ browser/keyboard-event-host event
                        key $ keyboard :key
                      when
                        and
                          or (= |p key) (= |s key) (= |d key) (= |i key)
                          or (keyboard :ctrl-key?) (keyboard :meta-key?)
                        event .prevent-default!
                      browser/element-dispatch-event! element $ browser/event-host $ calcit.js/new js/KeyboardEvent (keyboard :event-type) keyboard
                    , &unit
              calcit.js/aset el |_dirtyEventListener handler
              match action
                :mount $ browser/add-event-listener! |keydown handler
                :unmount $ browser/remove-event-listener! |keydown handler
                _ &unit
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Effect) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.key-event
          :require (respo-ui.core :as ui)
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input a list->
            respo.comp.space :refer $ space-x space-y
            app.config :refer $ dev? api-host
            js-ffi.browser :as browser
    'app.comp.nav $ %{} 'FileEntry
      :defs $ {}
        'comp-files-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-files-entry (cursor state files on-close)
            let
                selected-ns $ match (get state :ns)
                  (:some v)
                    match v
                      (String s) (Some s)
                      _ None
                  (:none) None
              div
                {} $ :class-name $ str-spaced css/expand css/row
                list->
                  {} $ :class-name css/expand
                  -> (keys files) &set:to-list sort $ map $ fn (ns)
                    [] ns $ div
                      {} (:class-name css-hover-entry)
                        :style $ if
                          = selected-ns $ Some ns
                          {} $ :background-color $ hsl 0 0 100
                          {}
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ app.schema/Op :states cursor $ assoc state :ns ns
                      <> ns
                space-x 8
                match selected-ns
                  (:none) (<> |)
                  (:some ns)
                    match (get files ns)
                      (:none) (<> |)
                      (:some file)
                        let
                            defs $ :defs file
                          div
                            {} $ :class-name css/expand
                            div
                              {}
                                :style $ {} $ :cursor :pointer
                                :on-click $ fn (e d!)
                                  fn-type $ Fn respo.schema/RespoEvent
                                    Fn schema/Op (-> Unit) (:features :io :state)
                                    -> Unit
                                    :features :io :state
                                  d! $ app.schema/Op :def-path $ assert-type ([] ns :ns) (List schema/DefinitionPathPart)
                              <> ns $ {} $ :font-family ui/font-code
                            space-y 8
                            list-> ({})
                              -> defs keys &set:to-list sort $ map $ fn (def-name)
                                [] def-name $ div
                                  {} (:class-name css-hover-entry)
                                    :style $ {} (:font-family ui/font-code) (:cursor :pointer) (:line-height 2) (:padding "|0 8px")
                                    :on-click $ fn (e d!)
                                      fn-type $ Fn respo.schema/RespoEvent
                                        Fn schema/Op (-> Unit) (:features :io :state)
                                        -> Unit
                                        :features :io :state
                                      d! $ app.schema/Op :def-path $ assert-type ([] ns :defs def-name) (List schema/DefinitionPathPart)
                                      on-close d!
                                  <> def-name
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) respo.schema/States (Map String schema/FileEntry)
            Fn
              Fn schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> respo.schema/Component
        'comp-menu $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-menu (states files on-close)
            let
                cursor $ read-cursor states
                default-state $ assert-type
                  {} (:query |) (:select-idx 0)
                  , respo.schema/States
                state $ read-state-map states default-state
                query $ match (get state :query)
                  (:some v)
                    match v
                      (String s) s
                      _ |
                  (:none) |
                select-idx $ match (get state :select-idx)
                  (:some v)
                    match v
                      (Number n) n
                      _ 0
                  (:none) 0
                entries $ search-entries files query
              [] (effect-focus |#query-box)
                div
                  {} $ :class-name $ str-spaced css/column css-menu
                  div
                    {} $ :class-name css/row-parted
                    input $ {} (:id |query-box) (:class-name css-query-box) (:value query) (:autofocus true)
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :states cursor $ -> state
                          assoc :query $ respo.core/event-value e
                          assoc :select-idx 0
                      :on-keydown $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        let
                            info $ respo.core/keyboard-info e
                          match (:key info)
                            |ArrowDown $ d! $ app.schema/Op :states cursor
                              assoc state :select-idx $ if
                                >= (inc select-idx) (count entries)
                                , select-idx $ inc select-idx
                            |ArrowUp $ d! $ app.schema/Op :states cursor
                              assoc state :select-idx $ if (> select-idx 0) (dec select-idx) 0
                            |Enter $ match (get entries select-idx)
                              (:some target)
                                do
                                  d! $ app.schema/Op :def-path target
                                  on-close d!
                                  d! $ app.schema/Op :states cursor $ assoc state :query |
                              (:none) &unit
                            |Escape $ on-close d!
                            _ &unit
                        , &unit
                    a $ {} (:inner-text "|×")
                      :style $ merge ui/link $ {} (:font-size 24) (:font-weight 100) (:text-decoration :none)
                        :color $ hsl 0 100 30
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        on-close d!
                  space-y 8
                  if (blank? query) (comp-files-entry cursor state files on-close) (comp-search-entry cursor state entries select-idx on-close)
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map String schema/FileEntry)
            Fn
              Fn schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> respo.schema/Component
        'comp-navbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navbar (store states)
            let
                cursor $ read-cursor states
                default-state $ assert-type
                  {} $ :menu? true
                  , respo.schema/States
                state $ read-state-map states default-state
                menu? $ match (get state :menu?)
                  (:some v)
                    match v
                      (Bool b) b
                      _ false
                  (:none) false
                command-plugin $ use-modal-with (>> states :command-modal)
                  {}
                    :style $ {} $ :max-width |80vw
                    :container-style $ {}
                    :backdrop-style $ {}
                    :render $ fn (on-close)
                      fn-type $ Fn
                        Fn
                          Fn schema/Op $ -> Unit
                          -> Unit
                        -> respo.schema/Component
                        :features :io :js-ffi :state
                      comp-command (>> states :command) store on-close
                  fn (next-cursor next-state)
                    fn-type $ Fn (List respo.schema/CoordKey) (Map respo.schema/CoordKey respo-alerts.schema/StateValue) (-> schema/Op)
                    app.schema/Op :states next-cursor $ assert-type next-state respo.schema/StateValue
                editor $ :editor store
                router $ :router store
                warning $ .unwrap-or (:warning store) |
              div ({})
                div
                  {} $ :class-name $ str-spaced css/row-parted css-navbar
                  span $ {} (:class-name css-hover-entry)
                    :style $ {} (:cursor :pointer) (:padding "|4px 8px") (:font-family "|Josefin Sans")
                      :color $ hsl 200 80 70
                    :inner-text |Hovernia
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                        :features :io :js-ffi :state
                      d! $ app.schema/Op :states cursor $ assoc state :menu? true
                      d! $ app.schema/Op :router $ app.schema/RouterState :name :editor :data None
                      (:event e) .prevent-default!
                      , &unit
                  div ({})
                    if
                      not $ identical? (:files store) (:saved-files store)
                      Some $ a $ {} (:inner-text |Save)
                        :class-name $ str-spaced css/link css/font-fancy
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                            :features :io :js-ffi :state
                          on-save (:files store) (:saved-files store) d!
                      , None
                    space-x 8
                    a $ {} (:inner-text |Command)
                      :class-name $ str-spaced css/link css/font-fancy
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op $ -> Unit
                          -> Unit
                          :features :io :state
                        .show command-plugin d!
                        , &unit
                if menu?
                  Some $ let
                      menu $ >> states :menu
                    respo.memo/memo-comp-by :header comp-menu menu (:files store)
                      fn (d!)
                        fn-type $ Fn
                          Fn schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :states cursor $ assoc state :menu? false
                  , None
                if
                  not $ blank? warning
                  Some $ div
                    {} $ :class-name $ str-spaced css/row-middle css-notice-area
                    div
                      {} (:style style-error)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :ok
                      <> warning
                    space-x 16
                    a $ {} (:class-name css/link) (:inner-text "|Try 6011")
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn schema/Op $ -> Unit
                          -> Unit
                          :features :io :js-ffi :state
                        load-files! d! true
                        , &unit
                  , None
                if
                  and
                    = :editor $ :name router
                    not menu?
                  Some $ comp-stack (:stack editor) (:pointer editor)
                  , None
                if (:picker-mode? editor)
                  Some $ comp-picker-mode
                  , None
                comp-key-event $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn schema/Op $ -> Unit
                    -> Unit
                    :features :io :js-ffi :state
                  let
                      info $ respo.core/keyboard-info e
                      meta? $ or (:meta? info) (:ctrl? info)
                      k $ :key info
                    cond
                        and meta? $ = |p k
                        if (:shift? info) (.show command-plugin d!)
                          d! $ app.schema/Op :states cursor $ assoc state :menu? (not menu?)
                      (and meta? (= |s k))
                        on-save (:files store) (:saved-files store) d!
                      true &unit
                  , &unit
                .render command-plugin
          :examples $ []
          :schema $ quote $ Fn schema/Store respo.schema/States (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-picker-mode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-picker-mode ()
            div
              {} (:title "|Click to disable")
                :style $ {} (:position :absolute) (:top 16) (:left 16) (:font-size 20) (:padding "|8px 16px") (:font-family ui/font-fancy) (:border-radius |8px) (:cursor :pointer)
                  :border $ str "|2px solid " $ hsl 180 30 60
                  :background-color $ hsl 120 80 80
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :picker-mode false
              <> "|Picker Mode"
              comp-key-event $ fn (e d!)
                fn-type $ Fn respo.schema/RespoEvent
                  Fn schema/Op $ -> Unit
                  -> Unit
                let
                    info $ respo.core/keyboard-info e
                  if
                    = |Escape $ :key info
                    d! $ app.schema/Op :picker-mode false
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component) (:features :io :state)
        'comp-search-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-search-entry (cursor state entries selected-idx on-close)
            list->
              {} $ :style ui/expand
              -> entries $ map-indexed $ fn (idx entry)
                let
                    style-selected $ if (= idx selected-idx)
                      {} $ :background-color $ hsl 0 0 100
                      {}
                  [] (str entry)
                    div
                      {} (:class-name css-hover-entry)
                        :style $ merge
                          {} (:line-height 2) (:font-family ui/font-code) (:cursor :pointer) (:padding "|0 8px")
                          , style-selected
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ app.schema/Op :def-path entry
                          on-close d!
                          d! $ app.schema/Op :states cursor $ assoc state :query |
                      if
                        = 2 $ count entry
                        <> $ str
                          path-part-text $ first entry
                          , "| :ns"
                        div ({})
                          <> $ path-part-text $ last entry
                          space-x 8
                          <>
                            path-part-text $ first entry
                            {} (:font-size 10)
                              :color $ hsl 0 0 70
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) respo.schema/States
            List $ List schema/DefinitionPathPart
            , Number
              Fn
                Fn schema/Op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              -> respo.schema/Component
        'css-menu $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-menu
            {} $ |& $ {} (:position :absolute) (:top 0) (:left 0) (:width 480) (:height |88vh) ("|×" 100) (:backdrop-filter "|blur(1.5px)") (:border-radius |6px) (:padding 8) (:border-width "|0 1px 1px 0") (:z-index 100)
              :border $ str "|1px solid " $ hsl 0 0 30
              :background-color $ hsl 0 0 20
          :examples $ []
          :schema $ quote String
        'css-navbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-navbar
            {} $ |& $ {} (:padding "|0px 8px") (:position :absolute) (:top 16) (:left 0) (:width |100%) (:height 0)
          :examples $ []
          :schema $ quote String
        'css-notice-area $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-notice-area
            {} $ |& $ {} (:position :fixed) (:bottom 0) (:left 0) (:font-size 14) (:font-family ui/font-code) (:padding "|8px 16px")
              :background-color $ hsl 0 0 0
          :examples $ []
          :schema $ quote String
        'css-query-box $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-query-box
            {} $ |& $ merge ui/input
              {} (:background-color |transparent) (:font-family ui/font-code) (:color |white)
          :examples $ []
          :schema $ quote String
        'effect-focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-focus (query) (action el at?)
            .?!select $ js/document.querySelector query
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :js-ffi)
        'path-part-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn path-part-text (part)
            match part
              (:none) |
              (:some value)
                match value
                  (String text) text
                  (Tag tag) (str tag)
          :examples $ []
          :schema $ quote $ Fn (Option schema/DefinitionPathPart) (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-path-text)
            :code $ quote $ do
              assert= | $ path-part-text None
              assert= |app.demo $ path-part-text $ Some |app.demo
              assert= |:defs $ path-part-text $ Some :defs
        'read-cursor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-cursor (states)
            match (get states :cursor)
              (:some v)
                match v
                  (List xs)
                    foldl xs
                      assert-type ([]) (List respo.schema/CoordKey)
                      fn (acc item)
                        fn-type $ Fn (List respo.schema/CoordKey) respo.schema/StateValue $ -> (List respo.schema/CoordKey)
                        match item
                          (Tag t) (append acc t)
                          (String s) (append acc s)
                          (Number n) (append acc n)
                          _ acc
                  _ $ assert-type ([]) (List respo.schema/CoordKey)
              (:none)
                assert-type ([]) (List respo.schema/CoordKey)
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            -> $ List respo.schema/CoordKey
        'read-state-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-state-map (states fallback)
            match (get states :data)
              (:some v)
                match v
                  (Map m) m
                  _ fallback
              (:none) fallback
          :examples $ []
          :schema $ quote $ Fn respo.schema/States respo.schema/States (-> respo.schema/States)
        'search-entries $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn search-entries (files query)
            let
                queries $ split query "| "
                entries $ mapcat (&map:to-list files)
                  fn (pair)
                    fn-type $ Fn (Tuple String schema/FileEntry)
                      -> $ List $ List schema/DefinitionPathPart
                    let[] (ns file) pair $ let
                        defs $ :defs file
                      concat
                        [] $ assert-type ([] ns :ns) (List schema/DefinitionPathPart)
                        map
                          sort $ &set:to-list $ keys defs
                          fn (name)
                            fn-type $ Fn String $ -> (List schema/DefinitionPathPart)
                            assert-type ([] ns :defs name) (List schema/DefinitionPathPart)
              concat
                filter entries $ fn (path)
                  and
                    = 3 $ count path
                    every? queries $ fn (part)
                      includes?
                        path-part-text $ nth path 2
                        , part
                filter entries $ fn (path)
                  and
                    = 2 $ count path
                    every? queries $ fn (part)
                      includes?
                        path-part-text $ nth path 0
                        , part
          :examples $ []
          :schema $ quote $ Fn (Map String schema/FileEntry) String
            -> $ List $ List schema/DefinitionPathPart
          :tests $ [] $ %{} 'TestEntry (:name |snapshot-struct-paths-and-search)
            :code $ quote $ let
                files $ {} $ |app.demo
                  schema/empty-file-entry
                    schema/empty-code-entry | $ [] |ns |app.demo
                    {}
                      |beta $ schema/empty-code-entry | $ [] |def |beta |1
                      |alpha $ schema/empty-code-entry | $ [] |def |alpha |1
              assert=
                []
                  assert-type ([] |app.demo :defs |alpha) (List schema/DefinitionPathPart)
                  assert-type ([] |app.demo :defs |beta) (List schema/DefinitionPathPart)
                  assert-type ([] |app.demo :ns) (List schema/DefinitionPathPart)
                search-entries files |
              assert=
                [] $ assert-type ([] |app.demo :defs |alpha) (List schema/DefinitionPathPart)
                search-entries files "|al ph"
              assert=
                [] $ assert-type ([] |app.demo :ns) (List schema/DefinitionPathPart)
                search-entries files |app
              assert= ([])
                search-entries ({}) |
        'style-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-error
            {} $ :color $ hsl 0 90 70
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.nav
          :require (respo-ui.core :as ui)
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input a list->
            respo.comp.space :refer $ space-x space-y
            app.config :refer $ dev? api-host
            app.widget :as widget
            respo-alerts.core :refer $ use-prompt use-modal-with
            app.comp.key-event :refer $ comp-key-event
            app.fetch :refer $ load-files!
            app.comp.stack :refer $ comp-stack
            app.style :refer $ css-hover-entry
            app.comp.command :refer $ comp-command on-save run-command
            respo.css :refer $ defstyle
            respo-ui.css :as css
            app.schema :as schema
    'app.comp.stack $ %{} 'FileEntry
      :defs $ {} $ 'comp-stack
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-stack (stack pointer)
            div ({})
              list->
                {} $ :style $ merge ui/column
                  {} (:position :absolute) (:opacity 0.8) (:top 32) (:left 8) (:z-index 0) (:align-items :flex-start) (:user-select :none)
                -> stack $ map-indexed $ fn (idx frame)
                  let
                      selected-style $ if (= idx pointer)
                        {} $ :background-color $ hsl 0 0 30
                        {}
                      part0 $ match (nth frame 0)
                        (:some p) (app.schema/path-part-string p)
                        (:none) |
                      part2 $ match (nth frame 2)
                        (:some p) (app.schema/path-part-string p)
                        (:none) |
                      kind $ match (nth frame 1)
                        (:some p)
                          match p
                            (Tag t) t
                            (String _) :unknown
                        (:none) :unknown
                    [] idx $ div
                      {} (:class-name css-hover-entry)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn app.schema/Op (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ app.schema/Op :stack-pointer idx
                        :style $ merge
                          {} (:cursor :pointer) (:padding "|4px 8px") (:border-radius |6px)
                          , selected-style
                      match kind
                        :ns $ <> part0
                        :defs $ div
                          {} $ :style ui/column
                          <> (str part0 |/)
                            {} (:font-size 10) (:line-height 1)
                              :color $ hsl 0 0 60
                          div ({})
                            <> part2 $ {} $ :color (hsl 0 0 100)
                        _ $ <> (str "|Err: " frame)
                          {} $ :color :red
              comp-key-event $ fn (e d!)
                fn-type $ Fn respo.schema/RespoEvent
                  Fn app.schema/Op $ -> Unit
                  -> Unit
                let
                    info $ respo.core/keyboard-info e
                    meta? $ or (:meta? info) (:ctrl? info)
                    key $ :key info
                  cond
                      and meta? $ = |k key
                      d! $ app.schema/Op :pointer-shrink pointer
                    (and meta? (= |j key))
                      d! $ app.schema/Op :pointer-down pointer
                    (and meta? (= |i key))
                      d! $ app.schema/Op :pointer-up pointer
                    true &unit
          :examples $ []
          :schema $ quote $ Fn
            List $ List app.schema/DefinitionPathPart
            , Number (-> respo.schema/Component) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.stack
          :require (respo-ui.core :as ui)
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input a list->
            respo.comp.space :refer $ space-x space-y
            app.widget :as widget
            app.comp.key-event :refer $ comp-key-event
            app.analyze :refer $ analyze-deps
            app.style :refer $ css-hover-entry
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'api-host $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def api-host
            str |http://
              .unwrap-or (get-env |host) |localhost
              , |: $ .unwrap-or (get-env |port) |6101
          :examples $ []
          :schema $ quote String
        'api-host-6011 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def api-host-6011
            str |http://
              .unwrap-or (get-env |host) |localhost
              , |: $ .unwrap-or (get-env |port) |6011
          :examples $ []
          :schema $ quote String
        'code-font $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def code-font "|Roboto Mono, monospace"
          :examples $ []
          :schema $ quote String
        'cors-headers $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def cors-headers
            {} (:Content-Type |data/cirru-edn) (:Access-Control-Allow-Origin |*) (:Access-Control-Allow-Methods |*)
          :examples $ []
          :schema $ quote $ Map Tag String
        'dot-radius $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dot-radius 4
          :examples $ []
          :schema $ quote Number
        'leaf-gap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def leaf-gap 16
          :examples $ []
          :schema $ quote Number
        'leaf-height $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def leaf-height 24
          :examples $ []
          :schema $ quote Number
        'line-height $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def line-height 32
          :examples $ []
          :schema $ quote Number
        'mocked? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mocked?
            &= |true $ .unwrap-or (get-env |mocked) |false
          :examples $ []
          :schema $ quote Bool
        'read-window-width $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-window-width () (decode-map-as js/window.innerWidth 'Number)
          :examples $ []
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:title |Phlox) (:icon |http://cdn.tiye.me/logo/quamolit.png) (:storage-key |phlox-workflow)
          :examples $ []
          :schema $ quote $ Map Tag String
        'twist-distance $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def twist-distance
            * 0.8 $ read-window-width
          :examples $ []
          :schema $ quote Number
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require $ |mobile-detect :default mobile-detect
    'app.container $ %{} 'FileEntry
      :defs $ {}
        'QuotedNode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion QuotedNode Symbol (List QuotedNode)
          :examples $ []
          :schema $ quote UnionDef
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                states $ :phlox-states store
                editor $ :editor store
                focus $ :focus editor
                files $ :files store
                router $ :router store
                package-name $ :package store
                deps-tree $ :deps-tree store
              match (:name router)
                :editor $ let
                    def-path $ app.schema/current-def-path editor
                    selected-entry $ if (empty? def-path) None $ app.schema/definition-at files def-path
                  match selected-entry
                    (:none)
                      text $ {} (:text "|No code selected")
                        :position $ [] -60 0
                        :style $ {} (:fill 0x66aaaa) (:font-size 20) (:font-family "|Josefin Sans")
                    (:some entry) (comp-editor entry focus def-path package-name)
                :deps-tree $ match deps-tree
                  (:none)
                    text $ {} (:text "|tree is empty")
                      :position $ [] 1 1
                      :style $ {} (:fill |red) (:font-size 14) (:font-family |Hind)
                  (:some tree)
                    comp-deps-tree tree (str package-name |.main/main!) package-name
                :deps-of $ match deps-tree
                  (:none)
                    text $ {} (:text "|tree is empty")
                      :position $ [] 1 1
                      :style $ {} (:fill |red) (:font-size 14) (:font-family |Hind)
                  (:some tree)
                    comp-deps-of tree
                      .unwrap-or (:data router) ([])
                      , package-name
                :call-tree $ match deps-tree
                  (:none)
                    text $ {} (:text "|tree is empty")
                      :position $ [] 1 1
                      :style $ {} (:fill |red) (:font-size 14) (:font-family |Hind)
                  (:some tree)
                    comp-call-tree (>> states :call-tree) tree
                      .unwrap-or (:data router) ([])
                      , package-name
                _ $ text $ {}
                  :text $ str "|Unknown router: " router
                  :position $ [] 1 1
                  :style $ {} (:fill |red) (:font-size 14) (:font-family |Hind)
          :examples $ []
          :schema $ quote $ Fn app.schema/Store (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-hint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-hint (states focus target)
            let
                cursor $ phlox.util/prop-cursor states
                default-pos $ assert-type ([] 400 -100) (List phlox.schema/PhloxPropValue)
                default-state $ assert-type
                  {} $ :p1 default-pos
                  Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
                state $ phlox.util/prop-map-or states :data default-state
                position $ match (get state :p1)
                  (:some v) v
                  (:none) default-pos
                pos-nums $ match position
                  (List xs)
                    foldl xs
                      assert-type ([]) (List Number)
                      fn (acc item)
                        fn-type $ Fn (List Number) phlox.schema/PhloxPropValue $ -> (List Number)
                        match item
                          (Number n) (append acc n)
                          _ acc
                  _ $ [] 400 -100
              container ({})
                comp-drag-point (>> states :p1)
                  {} (:hide-text? true) (:position position) (:radius 8)
                    :fill $ hslx 60 90 44
                    :on-change $ fn (next-position d!)
                      fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :p1 next-position
                text $ {}
                  :text $ slice
                    format-to-lisp $ turn-quoted target
                    , 0 $ Some 200
                  :position $ complex/add pos-nums $ [] 12 -6
                  :style $ {}
                    :fill $ hslx 200 40 50
                    :font-size 10
                    :font-family "|Roboto Mono, manospace"
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (List Number) CirruNode (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'turn-quoted $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn turn-quoted (target)
            match target
              (String token) (to-symbol token)
              (List children) (map children turn-quoted)
          :examples $ []
          :schema $ quote $ Fn CirruNode (-> QuotedNode)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.container
          :require
            phlox.core :refer $ defcomp >> hslx rect circle text container graphics create-list g polyline
            phlox.comp.button :refer $ comp-button
            phlox.comp.drag-point :refer $ comp-drag-point
            phlox.comp.slider :refer $ comp-slider
            app.math :refer $ divide-path multiply-path
            app.config :refer $ leaf-gap leaf-height line-height code-font api-host dot-radius twist-distance
            phlox.complex :as complex
            pointed-prompt.core :refer $ prompt-at!
            app.comp.deps-tree :refer $ comp-deps-tree
            app.analyze :refer $ lookup-target-def strip-at
            phlox.util :refer $ measure-text-width!
            app.comp.editor :refer $ comp-editor
            app.comp.deps-of :refer $ comp-deps-of
            app.comp.call-tree :refer $ comp-call-tree
            app.schema :refer $ definition-at
    'app.fetch $ %{} 'FileEntry
      :defs $ {}
        'FetchTextResponse $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FetchTextResponse
            .text $ Fn FetchTextResponse $ -> JsObject
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'load-files! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-files! (d! shared-editor?)
            ->
              if mocked? |//cors.cirru.org/compact.cirru $ str (if shared-editor? api-host-6011 api-host) |/compact-data
              js/fetch
              .?!then $ fn (res)
                fn-type $ Fn FetchTextResponse (-> JsObject) (:features :js-ffi)
                .text res
              .?!then $ fn (text)
                fn-type $ Fn String (-> Unit) (:features :io :js-ffi :state)
                match (persistence/parse-snapshot-text text)
                  (:ok snap)
                    do
                      d! $ app.schema/Op :load-files snap
                      d! $ app.schema/Op :ok
                  (:err msg)
                    do (js/console.log "|invalid snapshot:" msg)
                      d! $ app.schema/Op :warn msg
                , &unit
              .?!catch $ fn (err)
                fn-type $ Fn JsObject (-> Unit) (:features :io :js-ffi :state)
                d! $ app.schema/Op :warn $ decode-map-as (js/String err) 'String
                , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn schema/Op (-> Unit) (:features :io :state)
            , Bool (-> Unit) (:features :io :js-ffi :state)
        'transform-cirru-quoted $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn transform-cirru-quoted (text)
            match (persistence/parse-snapshot-text text)
              (:ok snap) snap
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn String (-> schema/SnapshotData)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-snapshot-metadata-and-map-values)
            :code $ quote $ let
                loaded $ transform-cirru-quoted "|{} (:package |app)\n  :files $ {}\n    |app.demo $ %{} :FileEntry (:extra |kept-file)\n      :ns $ %{} :CodeEntry (:doc |namespace) (:schema 'String) (:tests $ [] |kept-test)\n        :code $ quote $ ns app.demo\n      :defs $ {}\n        |demo $ %{} :CodeEntry (:doc |definition) (:schema 'String) (:tests $ [] |kept-test)\n          :code $ quote $ defn demo () |ok"
                file $ .unwrap $ get (:files loaded) |app.demo
                entry $ .unwrap $ get (:defs file) |demo
              assert= |app $ :package loaded
              assert=
                Some $ assert-type ||kept-file CirruNode
                get (:extra file) |:extra
              assert= |definition $ :doc entry
              assert=
                Some $ assert-type |'String CirruNode
                get (:extra entry) |:schema
              assert=
                Some $ assert-type ([] |[] ||kept-test) CirruNode
                get (:extra entry) |:tests
              assert=
                [] |defn |demo ([]) ||ok
                :code entry
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.fetch
          :require
            app.config :refer $ api-host api-host-6011 mocked?
            app.schema :as schema
            app.persistence :as persistence
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*render-hook! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *render-hook!
            fn ()
              fn-type $ Fn (-> Unit) (:features :io :state)
              , &unit
          :examples $ []
          :schema $ quote $ Ref
            Fn (-> Unit) (:features :io :state)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store schema/store
          :examples $ []
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry
          :doc "|真实框架边界接受一个输入并检查 Enum；Phlox/Respo 已负责 Tag 与游标转换，内部 updater 只接收 Enum。不生成未使用的 ID/时间戳或重复转换层。"
          :code $ quote $ defn dispatch! (operation)
            match operation
              (:effect-goto-def token)
                let
                    store @*store
                    files $ :files store
                    path $ app.schema/current-def-path $ :editor store
                    package-name $ :package store
                  match (lookup-target-def token files path package-name)
                    (:some target)
                      dispatch! $ app.schema/Op :def-path target
                    (:none)
                      dispatch! $ app.schema/Op :warn $ str "|not found: " token
              _ $ do
                reset! *store $ updater @*store operation
                let
                    hook! @*render-hook!
                  hook!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |single-operation-navigation-and-mixed-state)
            :code $ quote $ let
                before @*store
                loaded $ app.fetch/transform-cirru-quoted "|{} (:package |app)\n  :files $ {}\n    |app.demo $ %{} :FileEntry\n      :ns $ %{} :CodeEntry\n        :code $ quote $ ns app.demo\n      :defs $ {}\n        |main $ %{} :CodeEntry\n          :code $ quote $ defn main () (helper)\n        |helper $ %{} :CodeEntry\n          :code $ quote $ defn helper () |ok"
              reset! *store schema/store
              try
                do
                  dispatch! $ app.schema/Op :load-files loaded
                  dispatch! $ app.schema/Op :def-path $ assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
                  dispatch! $ app.schema/Op :effect-goto-def |helper
                  assert=
                    Some $ assert-type ([] |app.demo :defs |helper) (List schema/DefinitionPathPart)
                    get
                      :stack $ :editor @*store
                      , 1
                  assert= &unit $ dispatch! $ app.schema/Op :states
                    assert-type ([] :demo 0 :drag) (List respo.schema/CoordKey)
                    assert-type
                      {} $ :ready? true
                      , respo.schema/StateValue
                  let
                      s0 $ :states @*store
                      b1 $ match
                        .unwrap $ get s0 :demo
                        (Map m) m
                        _ $ {}
                      b2 $ match
                        .unwrap $ get b1 0
                        (Map m) m
                        _ $ {}
                      b3 $ match
                        .unwrap $ get b2 :drag
                        (Map m) m
                        _ $ {}
                      d $ match
                        .unwrap $ get b3 :data
                        (Map m) m
                        _ $ {}
                    assert=
                      Some $ assert-type true respo.schema/StateValue
                      get d :ready?
                  reset! *store before
                  , &unit
                fn (error) (reset! *store before) (raise error)
        'dispatch-phlox! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-phlox! (phlox-op)
            match phlox-op
              (:states cursor maybe-data)
                match maybe-data
                  (:some data)
                    dispatch! $ app.schema/Op :phlox-states cursor data
                  (:none) &unit
              (:op tag maybe-data)
                match tag
                  :router $ match maybe-data
                    (:some v)
                      match v
                        (Tag rname)
                          dispatch! $ app.schema/Op :router $ app.schema/RouterState :name rname :data None
                        (List xs)
                          let
                              rname $ match (first xs)
                                (:some h)
                                  match h
                                    (Tag t) t
                                    _ :editor
                                (:none) :editor
                              rdata $ foldl (rest xs)
                                assert-type ([]) (List String)
                                fn (acc item)
                                  fn-type $ Fn (List String) phlox.schema/PhloxPropValue $ -> (List String)
                                  match item
                                    (String s) (append acc s)
                                    _ acc
                            dispatch! $ app.schema/Op :router $ app.schema/RouterState :name rname :data (Some rdata)
                        _ &unit
                    (:none) &unit
                  :def-path $ match maybe-data
                    (:some v)
                      dispatch! $ app.schema/Op :def-path $ phlox->def-path v
                    (:none) &unit
                  :focus-or-pick $ match maybe-data
                    (:some v)
                      dispatch! $ app.schema/Op :focus-or-pick $ phlox->nums v
                    (:none) &unit
                  :warn $ match maybe-data
                    (:some v)
                      match v
                        (String s)
                          dispatch! $ app.schema/Op :warn s
                        _ &unit
                    (:none) &unit
                  :effect-goto-def $ match maybe-data
                    (:some v)
                      match v
                        (String s)
                          dispatch! $ app.schema/Op :effect-goto-def s
                        _ &unit
                    (:none) &unit
                  :cirru-edit-node $ match maybe-data
                    (:some v)
                      match v
                        (List xs)
                          let
                              coord $ phlox->nums $ .unwrap-or (get xs 0)
                                assert-type ([]) phlox.schema/PhloxPropValue
                              node $ phlox->cirru $ .unwrap-or (get xs 1) (assert-type | phlox.schema/PhloxPropValue)
                            dispatch! $ app.schema/replace-node-op coord node
                        _ &unit
                    (:none) &unit
                  :call-cirru-edit $ match maybe-data
                    (:some v)
                      match (phlox->edit-op v)
                        (:some edit-op)
                          dispatch! $ app.schema/Op :call-cirru-edit edit-op
                        (:none) &unit
                    (:none) &unit
                  _ &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxOp (-> Unit) (:features :io :js-ffi :state)
        'handle-global-keys $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-global-keys ()
            js/window.addEventListener |keydown $ fn (event)
              cond $ true $ js/console.log event
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (; js/console.log PIXI)
            if dev? $ calcit.js/load-console-formatter!
            ->
              ffi-load-font $ calcit.js/new FontFaceObserver "|Roboto Mono"
              .?!then $ fn (event) (render-app!)
            reset! *render-hook! $ fn ()
              fn-type $ Fn (-> Unit) (:features :io :state)
              render-app!
            when mobile? (render-control!) (start-control-loop! 8 on-control-event)
            load-files! dispatch! false
            ; handle-global-keys
            println "|App Started"
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            match (respo-browser/query-selector |.app)
              (:some element) element
              (:none) (raise "|Missing .app mount element")
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'phlox->cirru $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox->cirru (val)
            match val
              (String s) s
              (List xs) (map xs phlox->cirru)
              _ |
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxPropValue (-> CirruNode)
        'phlox->def-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox->def-path (val)
            match val
              (List xs)
                foldl xs
                  assert-type ([]) (List schema/DefinitionPathPart)
                  fn (acc item)
                    fn-type $ Fn (List schema/DefinitionPathPart) phlox.schema/PhloxPropValue $ -> (List schema/DefinitionPathPart)
                    match item
                      (String s) (append acc s)
                      (Tag t) (append acc t)
                      _ acc
              _ $ []
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxPropValue
            -> $ List schema/DefinitionPathPart
        'phlox->edit-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox->edit-op (val)
            match val
              (List xs)
                match (first xs)
                  (:none) None
                  (:some head)
                    match head
                      (Tag tag)
                        let
                            arg1 $ .unwrap-or (get xs 1)
                              assert-type ([]) phlox.schema/PhloxPropValue
                          match tag
                            :update-token $ let
                                tok $ match (get xs 2)
                                  (:some v)
                                    match v
                                      (String s) s
                                      _ |
                                  (:none) |
                              Some $ app.schema/update-token-op (phlox->nums arg1) tok
                            :after-token $ Some $ cirru-editor.schema/EditOp :after-token (phlox->nums arg1)
                            :fold-node $ Some $ cirru-editor.schema/EditOp :fold-node (phlox->nums arg1)
                            :unfold-expression $ Some $ cirru-editor.schema/EditOp :unfold-expression (phlox->nums arg1)
                            :unfold-token $ Some $ cirru-editor.schema/EditOp :unfold-token (phlox->nums arg1)
                            :before-expression $ Some $ cirru-editor.schema/EditOp :before-expression (phlox->nums arg1)
                            :after-expression $ Some $ cirru-editor.schema/EditOp :after-expression (phlox->nums arg1)
                            :prepend-expression $ Some $ cirru-editor.schema/EditOp :prepend-expression (phlox->nums arg1)
                            :append-expression $ Some $ cirru-editor.schema/EditOp :append-expression (phlox->nums arg1)
                            :before-token $ Some $ cirru-editor.schema/EditOp :before-token (phlox->nums arg1)
                            :remove-node $ Some $ cirru-editor.schema/EditOp :remove-node (phlox->nums arg1)
                            :focus-to $ Some $ cirru-editor.schema/EditOp :focus-to (phlox->nums arg1)
                            :node-up $ Some $ cirru-editor.schema/EditOp :node-up (phlox->nums arg1)
                            :expression-down $ Some $ cirru-editor.schema/EditOp :expression-down (phlox->nums arg1)
                            :node-left $ Some $ cirru-editor.schema/EditOp :node-left (phlox->nums arg1)
                            :node-right $ Some $ cirru-editor.schema/EditOp :node-right (phlox->nums arg1)
                            :command-copy $ Some $ cirru-editor.schema/EditOp :command-copy (phlox->nums arg1)
                            :command-cut $ Some $ cirru-editor.schema/EditOp :command-cut (phlox->nums arg1)
                            :command-paste $ Some $ cirru-editor.schema/EditOp :command-paste (phlox->nums arg1)
                            :tree-reset $ Some $ cirru-editor.schema/EditOp :tree-reset (phlox->cirru arg1)
                            :duplicate-expression $ Some $ cirru-editor.schema/EditOp :duplicate-expression (phlox->nums arg1)
                            _ None
                      _ None
              _ None
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxPropValue
            -> $ Option cirru-editor.schema/EditOp
        'phlox->nums $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn phlox->nums (val)
            match val
              (List xs)
                foldl xs
                  assert-type ([]) (List Number)
                  fn (acc item)
                    fn-type $ Fn (List Number) phlox.schema/PhloxPropValue $ -> (List Number)
                    match item
                      (Number n) (append acc n)
                      _ acc
              _ $ []
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxPropValue
            -> $ List Number
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-phlox-caches!) (respo/clear-cache!)
                reset! *render-hook! $ fn ()
                  fn-type $ Fn (-> Unit) (:features :io :state)
                  render-app!
                render-app!
                when mobile? $ replace-control-loop! 8 on-control-event
                show-hud! |ok~ |Ok
              show-hud! |error $ decode-map-as (js/String build-errors) 'String
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! (comp-container @*store) dispatch-phlox! $ {}
            render-navbar!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-navbar! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-navbar! ()
            let
                store @*store
              respo/render! (mount-target)
                comp-navbar store $ >> (:states store) :dom
                , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'show-hud! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn show-hud! (kind msg)
            match
              try-js-cast hud! $ Fn String String (-> Unit) (:features :js-ffi)
              (:some f) (f kind msg)
              (:none) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require (|pixi.js :as PIXI)
            phlox.core :refer $ render! clear-phlox-caches! on-control-event ffi-load-font
            app.container :refer $ comp-container
            app.schema :as schema
            phlox.config :refer $ dev? mobile?
            app.updater :refer $ updater
            |fontfaceobserver-es :default FontFaceObserver
            |./calcit.build-errors.mjs :default build-errors
            |bottom-tip :default hud!
            touch-control.core :refer $ render-control! start-control-loop! replace-control-loop!
            app.comp.nav :refer $ comp-navbar on-save
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input
            respo.core :as respo
            respo.comp.space :refer $ space-x space-y
            app.fetch :refer $ load-files!
            app.analyze :refer $ lookup-target-def
            respo.ffi.browser :as respo-browser
    'app.math $ %{} 'FileEntry
      :defs $ {}
        'add-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-path (p q)
            let[] (a b) p $ let[] (x y) q $ [] (+ a x) (+ b y)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
        'divide-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn divide-path (p q)
            let[] (x y) p $ let[] (a b) q $ let
                inverted $ / 1 $ + (* a a) (* b b)
              []
                * inverted $ + (* x a) (* y b)
                * inverted $ - (* y a) (* x b)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
        'divide-x $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn divide-x (point x)
            []
              /
                .unwrap-or (first point) 0
                , x
              /
                .unwrap-or (last point) 0
                , x
          :examples $ []
          :schema $ quote $ Fn (List Number) Number
            -> $ List Number
        'invert-y $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn invert-y (point)
            let[] (x y) point $ [] x $ negate y
          :examples $ []
          :schema $ quote $ Fn (List Number)
            -> $ List Number
        'multiply-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn multiply-path (p q)
            let[] (a b) p $ let[] (x y) q $ []
              - (* a x) (* b y)
              + (* a y) (* b x)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
        'rand-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rand-color ()
            floor $ * (random) 0xffffff
          :examples $ []
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'rand-point $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rand-point (n & xs)
            let
                m0 $ .unwrap-or (first xs) n
              []
                -
                  round $ * 0.2 n
                  floor $ * (random) n
                -
                  round $ * 0.2 m0
                  floor $ * (random) m0
          :examples $ []
          :schema $ quote $ Fn Number (& Number)
            -> $ List Number
            :features :js-ffi
        'rough-size $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rough-size (point)
            let[] (x y) point $ + (abs x) (abs y)
          :examples $ []
          :schema $ quote $ Fn (List Number) (-> Number)
        'subtract-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn subtract-path (p q)
            let[] (a b) p $ let[] (x y) q $ [] (- a x) (- b y)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.math
          :require $ js-ffi.browser :refer $ random
    'app.persistence $ %{} 'FileEntry
      :defs $ {}
        'apply-file-patch-ast $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-file-patch-ast (file-node fp)
            match (parse-struct-pairs file-node |FileEntry)
              (:err msg) (Result :err msg)
              (:ok pairs)
                let
                    updated $ foldl pairs
                      Result :ok $ assert-type ([] |%{} |'FileEntry) (List CirruNode)
                      fn (acc pair)
                        fn-type $ Fn
                          Result (List CirruNode) String
                          Tuple String CirruNode
                          -> $ Result (List CirruNode) String
                        match acc
                          (:err msg) (Result :err msg)
                          (:ok items)
                            let[] (k v) pair $ match k
                              |:ns $ match (:ns fp)
                                (:none)
                                  Result :ok $ append items $ cirru-pair k v
                                (:some ns-entry)
                                  Result :ok $ append items $ cirru-pair k (encode-code-entry ns-entry)
                              |:defs $ match
                                merge-ast-code-map v (:removed-defs fp) (:added-defs fp) (:changed-defs fp)
                                (:err msg) (Result :err msg)
                                (:ok next-defs)
                                  Result :ok $ append items $ cirru-pair k next-defs
                              _ $ Result :ok $ append items (cirru-pair k v)
                  match updated
                    (:err msg) (Result :err msg)
                    (:ok items) (Result :ok items)
          :examples $ []
          :schema $ quote $ Fn CirruNode schema/FilePatch
            -> $ Result CirruNode String
        'apply-patch-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-patch-text (snapshot-text patch-text)
            match (parse-patch-text patch-text)
              (:err msg) (Result :err msg)
              (:ok patch)
                match (try-parse-cirru-list snapshot-text)
                  (:err msg) (Result :err msg)
                  (:ok roots)
                    match (first roots)
                      (:none) (Result :err "|Empty snapshot text")
                      (:some root)
                        match (parse-map-pairs root)
                          (:err msg) (Result :err msg)
                          (:ok pairs)
                            let
                                updated $ foldl pairs
                                  Result :ok $ assert-type ([] |{}) (List CirruNode)
                                  fn (acc pair)
                                    fn-type $ Fn
                                      Result (List CirruNode) String
                                      Tuple String CirruNode
                                      -> $ Result (List CirruNode) String
                                    match acc
                                      (:err msg) (Result :err msg)
                                      (:ok items)
                                        let[] (k v) pair $ if (= k |:files)
                                          match (apply-patch-to-files-ast v patch)
                                            (:err msg) (Result :err msg)
                                            (:ok next-files)
                                              Result :ok $ append items $ cirru-pair k next-files
                                          Result :ok $ append items $ cirru-pair k v
                              match updated
                                (:err msg) (Result :err msg)
                                (:ok items)
                                  Result :ok $ format-cirru-doc items
          :examples $ []
          :schema $ quote $ Fn String String
            -> $ Result String String
        'apply-patch-to-files-ast $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-patch-to-files-ast (files-node patch)
            match (parse-map-pairs files-node)
              (:err msg) (Result :err msg)
              (:ok pairs)
                let
                    removed $ :removed patch
                    added $ :added patch
                    changed $ :changed patch
                    key-index $ foldl pairs
                      assert-type ({}) (Map String String)
                      fn (acc pair)
                        fn-type $ Fn (Map String String) (Tuple String CirruNode)
                          -> $ Map String String
                        let[] (raw-k _v) pair $ assoc acc (decode-cirru-str raw-k) raw-k
                    kept-res $ foldl pairs
                      Result :ok $ assert-type ([])
                        List $ Tuple String CirruNode
                      fn (acc pair)
                        fn-type $ Fn
                          Result
                            List $ Tuple String CirruNode
                            , String
                          Tuple String CirruNode
                          -> $ Result
                            List $ Tuple String CirruNode
                            , String
                        match acc
                          (:err msg) (Result :err msg)
                          (:ok out)
                            let[] (raw-k val-node) pair $ let
                                name $ decode-cirru-str raw-k
                              cond
                                  contains? removed name
                                  Result :ok out
                                (contains? changed name)
                                  match
                                    apply-file-patch-ast val-node $ .unwrap $ get changed name
                                    (:err msg) (Result :err msg)
                                    (:ok next-file)
                                      Result :ok $ append out $ decode-map-as ([] raw-k next-file) (Tuple String CirruNode)
                                true $ Result :ok $ append out pair
                  match kept-res
                    (:err msg) (Result :err msg)
                    (:ok kept)
                      let
                          with-added $ &map:fold-kv added kept $ fn (acc name file)
                            fn-type $ Fn
                              List $ Tuple String CirruNode
                              , String schema/FileEntry $ ->
                                List $ Tuple String CirruNode
                            let
                                raw-k $ .unwrap-or (get key-index name) (cirru-str-token name)
                              append acc $ decode-map-as
                                [] raw-k $ encode-file-entry file
                                Tuple String CirruNode
                          out-list $ foldl with-added
                            assert-type ([] |{}) (List CirruNode)
                            fn (acc pair)
                              fn-type $ Fn (List CirruNode) (Tuple String CirruNode)
                                -> $ List CirruNode
                              let[] (rk rv) pair $ append acc $ cirru-pair rk rv
                        Result :ok out-list
          :examples $ []
          :schema $ quote $ Fn CirruNode schema/SnapshotPatch
            -> $ Result CirruNode String
        'build-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn build-patch (files saved-files)
            let
                replaced $ keys $ filter-map-kv files
                  fn (name file)
                    fn-type $ Fn String schema/FileEntry $ -> (MapEntryDecision String Bool)
                    match (get saved-files name)
                      (:none) (MapEntryDecision :drop)
                      (:some previous)
                        if
                          = (:extra file) (:extra previous)
                          MapEntryDecision :drop
                          MapEntryDecision :keep name true
                removed $ union
                  difference (keys saved-files) (keys files)
                  , replaced
                added $ filter-map-kv files $ fn (name file)
                  fn-type $ Fn String schema/FileEntry $ -> (MapEntryDecision String schema/FileEntry)
                  if
                    or (contains? replaced name)
                      not $ contains? saved-files name
                    MapEntryDecision :keep name file
                    MapEntryDecision :drop
                changed $ filter-map-kv files $ fn (name file)
                  fn-type $ Fn String schema/FileEntry $ -> (MapEntryDecision String schema/FilePatch)
                  if (contains? replaced name) (MapEntryDecision :drop)
                    match (get saved-files name)
                      (:none) (MapEntryDecision :drop)
                      (:some previous)
                        if (= file previous) (MapEntryDecision :drop)
                          let
                              ns-change $ if
                                = (:ns file) (:ns previous)
                                , None $ Some (:ns file)
                              cur-defs $ :defs file
                              prev-defs $ :defs previous
                              removed-defs $ difference (keys prev-defs) (keys cur-defs)
                              added-defs $ filter-map-kv cur-defs $ fn (def-name entry)
                                fn-type $ Fn String schema/CodeEntry $ -> (MapEntryDecision String schema/CodeEntry)
                                if (contains? prev-defs def-name) (MapEntryDecision :drop) (MapEntryDecision :keep def-name entry)
                              changed-defs $ filter-map-kv cur-defs $ fn (def-name entry)
                                fn-type $ Fn String schema/CodeEntry $ -> (MapEntryDecision String schema/CodeEntry)
                                match (get prev-defs def-name)
                                  (:none) (MapEntryDecision :drop)
                                  (:some prev-entry)
                                    if (= entry prev-entry) (MapEntryDecision :drop) (MapEntryDecision :keep def-name entry)
                            MapEntryDecision :keep name $ schema/FilePatch :ns ns-change :removed-defs removed-defs :added-defs added-defs :changed-defs changed-defs
              schema/SnapshotPatch :removed removed :added added :changed changed
          :examples $ []
          :schema $ quote $ Fn (Map String schema/FileEntry) (Map String schema/FileEntry) (-> schema/SnapshotPatch)
          :tests $ [] $ %{} 'TestEntry
            :name |serialized-save-roundtrip-preserves-snapshot-metadata
            :code $ quote $ let
                raw-text "|{} (:package |app) (:extra-root |kept-root)\n  :configs $ {} (:init-fn |app.keep/main)\n  :files $ {}\n    'app.keep $ %{} :FileEntry (:extra |kept-file)\n      :ns $ %{} :CodeEntry (:doc |namespace)\n        :code $ quote $ ns app.keep\n      :defs $ {}\n        'main $ %{} :CodeEntry (:doc |kept-doc) (:schema 'String)\n          :tests $ []\n            {} (:name |returns-label) (:tags $ #{} :unit)\n              :code $ quote $ assert= |old main\n          :code $ quote $ def main |old\n        'gone $ %{} :CodeEntry (:doc |remove-me)\n          :code $ quote $ def gone 1\n        |same $ %{} :CodeEntry (:doc |untouched)\n          :code $ quote $ def same 2\n    |app.meta $ %{} :FileEntry (:extra |old-meta)\n      :ns $ %{} :CodeEntry (:doc |metadata)\n        :code $ quote $ ns app.meta\n      :defs $ {}\n    'app.removed $ %{} :FileEntry\n      :ns $ %{} :CodeEntry (:doc |removed)\n        :code $ quote $ ns app.removed\n      :defs $ {}\n"
                loaded $ app.fetch/transform-cirru-quoted raw-text
                before $ :files loaded
                path $ assert-type ([] |app.keep :defs |main) (List schema/DefinitionPathPart)
                original $ .unwrap $ schema/definition-at before path
                changed $ assoc original :code $ [] |def |main ||new
                base1 $ schema/assoc-definition before path changed
                base2 $ schema/assoc-definition base1
                  assert-type ([] |app.keep :defs |added) (List schema/DefinitionPathPart)
                  schema/rename-entry changed |added
                base3 $ schema/dissoc-definition base2 $ assert-type ([] |app.keep :defs |gone) (List schema/DefinitionPathPart)
                ns-entry $ .unwrap $ schema/definition-at base3
                  assert-type ([] |app.keep :ns) (List schema/DefinitionPathPart)
                base4 $ schema/assoc-definition base3
                  assert-type ([] |app.keep :ns) (List schema/DefinitionPathPart)
                  assoc ns-entry :doc "|changed namespace doc"
                meta $ .unwrap $ get base4 |app.meta
                new-file $ assoc meta :ns $ schema/rename-entry (:ns meta) |app.new
                after $ -> base4 (dissoc |app.removed)
                  assoc |app.meta $ assoc meta :extra $ assoc (:extra meta) |:extra (assert-type ||new-meta CirruNode)
                  assoc |app.new new-file
                patch $ build-patch after before
                wire-text $ serialize-patch patch
                saved-text $ match (apply-patch-text raw-text wire-text)
                  (:ok t) t
                  (:err msg) (raise msg)
                restored $ app.fetch/transform-cirru-quoted saved-text
                saved-files $ :files restored
                saved-keep $ .unwrap $ get saved-files |app.keep
                saved-entry $ .unwrap $ get (:defs saved-keep) |main
                noop $ build-patch before before
              assert= true $ includes? saved-text |'app.keep
              assert= true $ includes? saved-text |'main
              assert= false $ includes? saved-text |'gone
              assert=
                Some $ assert-type ||kept-root CirruNode
                get (:extra restored) |:extra-root
              assert=
                get (:extra loaded) |:configs
                get (:extra restored) |:configs
              assert= after saved-files
              assert= |kept-doc $ :doc saved-entry
              assert=
                Some $ assert-type |'String CirruNode
                get (:extra saved-entry) |:schema
              assert=
                get (:extra original) |:tests
                get (:extra saved-entry) |:tests
              assert=
                Some $ assert-type ||kept-file CirruNode
                get (:extra saved-keep) |:extra
              assert=
                Some $ assert-type ||new-meta CirruNode
                get
                  :extra $ .unwrap $ get saved-files |app.meta
                  , |:extra
              assert= None $ get saved-files |app.removed
              assert= true $ contains? (:removed patch) |app.meta
              assert= true $ contains? (:added patch) |app.meta
              assert= ({}) (:added noop)
              assert= ({}) (:changed noop)
              assert= (#{}) (:removed noop)
        'cirru-pair $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn cirru-pair (k v)
            let
                kn $ assert-type k CirruNode
              assert-type ([] kn v) (List CirruNode)
          :examples $ []
          :schema $ quote $ Fn String CirruNode (-> CirruNode)
        'cirru-str-token $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn cirru-str-token (s) (str || s)
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'decode-cirru-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-cirru-str (token)
            cond
                starts-with? token ||
                slice token 1
              (starts-with? token |') (slice token 1)
              true token
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'encode-code-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-code-entry (entry)
            let
                head1 $ assert-type |%{} CirruNode
                head2 $ assert-type |'CodeEntry CirruNode
                doc-pair $ cirru-pair |:doc $ cirru-str-token (:doc entry)
                code-pair $ cirru-pair |:code $ cirru-pair |quote (:code entry)
                base $ assert-type ([] head1 head2 doc-pair code-pair) (List CirruNode)
              &map:fold-kv (:extra entry) base $ fn (acc k v)
                fn-type $ Fn (List CirruNode) String CirruNode $ -> (List CirruNode)
                append acc $ cirru-pair k v
          :examples $ []
          :schema $ quote $ Fn schema/CodeEntry (-> CirruNode)
        'encode-code-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-code-map (defs)
            &map:fold-kv defs
              assert-type ([] |{}) (List CirruNode)
              fn (acc name entry)
                fn-type $ Fn (List CirruNode) String schema/CodeEntry $ -> (List CirruNode)
                append acc $ cirru-pair (cirru-str-token name) (encode-code-entry entry)
          :examples $ []
          :schema $ quote $ Fn (Map String schema/CodeEntry) (-> CirruNode)
        'encode-file-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-file-entry (file)
            let
                head1 $ assert-type |%{} CirruNode
                head2 $ assert-type |'FileEntry CirruNode
                ns-pair $ cirru-pair |:ns $ encode-code-entry (:ns file)
                defs-pair $ cirru-pair |:defs $ encode-code-map (:defs file)
                base $ assert-type ([] head1 head2 ns-pair defs-pair) (List CirruNode)
              &map:fold-kv (:extra file) base $ fn (acc k v)
                fn-type $ Fn (List CirruNode) String CirruNode $ -> (List CirruNode)
                append acc $ cirru-pair k v
          :examples $ []
          :schema $ quote $ Fn schema/FileEntry (-> CirruNode)
        'encode-file-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-file-map (files)
            &map:fold-kv files
              assert-type ([] |{}) (List CirruNode)
              fn (acc name file)
                fn-type $ Fn (List CirruNode) String schema/FileEntry $ -> (List CirruNode)
                append acc $ cirru-pair (cirru-str-token name) (encode-file-entry file)
          :examples $ []
          :schema $ quote $ Fn (Map String schema/FileEntry) (-> CirruNode)
        'encode-file-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-file-patch (fp)
            let
                head $ assert-type |{} CirruNode
                p1 $ cirru-pair |:removed-defs $ encode-set-strings (:removed-defs fp)
                p2 $ cirru-pair |:added-defs $ encode-code-map (:added-defs fp)
                p3 $ cirru-pair |:changed-defs $ encode-code-map (:changed-defs fp)
                base $ assert-type ([] head p1 p2 p3) (List CirruNode)
              match (:ns fp)
                (:none) base
                (:some ns-entry)
                  append base $ cirru-pair |:ns $ encode-code-entry ns-entry
          :examples $ []
          :schema $ quote $ Fn schema/FilePatch (-> CirruNode)
        'encode-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-patch (patch)
            let
                head $ assert-type |{} CirruNode
                changed-node $ &map:fold-kv (:changed patch)
                  assert-type ([] |{}) (List CirruNode)
                  fn (acc name fp)
                    fn-type $ Fn (List CirruNode) String schema/FilePatch $ -> (List CirruNode)
                    append acc $ cirru-pair (cirru-str-token name) (encode-file-patch fp)
                p1 $ cirru-pair |:removed $ encode-set-strings (:removed patch)
                p2 $ cirru-pair |:added $ encode-file-map (:added patch)
                p3 $ cirru-pair |:changed changed-node
              assert-type ([] head p1 p2 p3) (List CirruNode)
          :examples $ []
          :schema $ quote $ Fn schema/SnapshotPatch (-> CirruNode)
        'encode-set-strings $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-set-strings (items)
            foldl (.to-list items)
              assert-type ([] |#{}) (List CirruNode)
              fn (acc s)
                fn-type $ Fn (List CirruNode) String $ -> (List CirruNode)
                append acc $ cirru-str-token s
          :examples $ []
          :schema $ quote $ Fn (Set String) (-> CirruNode)
        'escape-cirru-leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn escape-cirru-leaf (s)
            let
                needs? $ or (empty? s) (includes? s "| ") (includes? s "|\"") (includes? s "|\n") (includes? s "|\t") (includes? s "|(") (includes? s "|)") (includes? s |$) (includes? s |,)
              if needs?
                let
                    s1 $ &str:replace s |\ |\\
                    s2 $ &str:replace s1 "|\"" "|\\\""
                    s3 $ &str:replace s2 "|\n" |\n
                    s4 $ &str:replace s3 "|\t" |\t
                  str "|\"" s4 "|\""
                , s
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'format-cirru-doc $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-cirru-doc (root)
            match root
              (String s) (escape-cirru-leaf s)
              (List xs)
                if (empty? xs) | $ let
                    head $ format-cirru-node $ .unwrap (first xs)
                    tail $ rest xs
                  if (empty? tail) head $ str head "|\n" $ join-string
                    map tail $ fn (item)
                      str "|  " $ match item
                        (String s) (escape-cirru-leaf s)
                        (List ys)
                          join-string (map ys format-cirru-node) "| "
                    , "|\n"
          :examples $ []
          :schema $ quote $ Fn CirruNode (-> String)
        'format-cirru-node $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-cirru-node (node)
            match node
              (String s) (escape-cirru-leaf s)
              (List xs)
                str "|("
                  join-string (map xs format-cirru-node) "| "
                  , "|)"
          :examples $ []
          :schema $ quote $ Fn CirruNode (-> String)
        'merge-ast-code-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn merge-ast-code-map (node removed added changed)
            match (parse-map-pairs node)
              (:err msg) (Result :err msg)
              (:ok pairs)
                let
                    kept $ foldl pairs
                      assert-type ([])
                        List $ Tuple String CirruNode
                      fn (acc pair)
                        fn-type $ Fn
                          List $ Tuple String CirruNode
                          Tuple String CirruNode
                          -> $ List $ Tuple String CirruNode
                        let[] (raw-k val-node) pair $ let
                            name $ decode-cirru-str raw-k
                          cond
                              contains? removed name
                              , acc
                            (contains? changed name)
                              append acc $ decode-map-as
                                [] raw-k $ encode-code-entry $ .unwrap (get changed name)
                                Tuple String CirruNode
                            (contains? added name)
                              append acc $ decode-map-as
                                [] raw-k $ encode-code-entry $ .unwrap (get added name)
                                Tuple String CirruNode
                            true $ append acc pair
                    existing-names $ foldl pairs
                      assert-type (#{}) (Set String)
                      fn (acc pair)
                        fn-type $ Fn (Set String) (Tuple String CirruNode)
                          -> $ Set String
                        let[] (raw-k _v) pair $ include acc $ decode-cirru-str raw-k
                    with-added $ &map:fold-kv added kept $ fn (acc name entry)
                      fn-type $ Fn
                        List $ Tuple String CirruNode
                        , String schema/CodeEntry $ ->
                          List $ Tuple String CirruNode
                      if
                        and (contains? existing-names name)
                          not $ contains? removed name
                        , acc $ append acc $ decode-map-as
                          [] (cirru-str-token name) (encode-code-entry entry)
                          Tuple String CirruNode
                    out-list $ foldl with-added
                      assert-type ([] |{}) (List CirruNode)
                      fn (acc pair)
                        fn-type $ Fn (List CirruNode) (Tuple String CirruNode)
                          -> $ List CirruNode
                        let[] (rk rv) pair $ append acc $ cirru-pair rk rv
                  Result :ok out-list
          :examples $ []
          :schema $ quote $ Fn CirruNode (Set String) (Map String schema/CodeEntry) (Map String schema/CodeEntry)
            -> $ Result CirruNode String
        'parse-code-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-code-entry (node)
            match (parse-struct-pairs node |CodeEntry)
              (:err msg) (Result :err msg)
              (:ok pairs)
                let
                    init $ schema/CodeEntry :doc | :code ([]) :extra $ {}
                  foldl pairs (Result :ok init)
                    fn (acc pair)
                      fn-type $ Fn (Result schema/CodeEntry String) (Tuple String CirruNode)
                        -> $ Result schema/CodeEntry String
                      match acc
                        (:err msg) (Result :err msg)
                        (:ok entry)
                          let[] (k v) pair $ match k
                            |:doc $ match v
                              (String s)
                                Result :ok $ assoc entry :doc $ decode-cirru-str s
                              (List _) (Result :err "|Expected string :doc in CodeEntry")
                            |:code $ match v
                              (String s)
                                Result :err $ str "|Expected quote list for :code, got: " s
                              (List xs)
                                let
                                    quote-head? $ if
                                      = 2 $ count xs
                                      match
                                        .unwrap $ get xs 0
                                        (String h) (= h |quote)
                                        (List _) false
                                      , false
                                  if quote-head?
                                    let
                                        body $ .unwrap $ get xs 1
                                      match body
                                        (List tree)
                                          Result :ok $ assoc entry :code tree
                                        (String leaf)
                                          Result :ok $ assoc entry :code $ [] leaf
                                    Result :err "|Expected (quote ...) for :code in CodeEntry"
                            _ $ Result :ok $ assoc entry :extra
                              assoc (:extra entry) k v
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result schema/CodeEntry String
        'parse-code-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-code-map (node)
            match (parse-map-pairs node)
              (:err msg) (Result :err msg)
              (:ok pairs)
                foldl pairs
                  Result :ok $ assert-type ({}) (Map String schema/CodeEntry)
                  fn (acc pair)
                    fn-type $ Fn
                      Result (Map String schema/CodeEntry) String
                      Tuple String CirruNode
                      -> $ Result (Map String schema/CodeEntry) String
                    match acc
                      (:err msg) (Result :err msg)
                      (:ok defs)
                        let[] (raw-k v) pair $ match (parse-code-entry v)
                          (:err msg) (Result :err msg)
                          (:ok entry)
                            Result :ok $ assoc defs (decode-cirru-str raw-k) entry
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result (Map String schema/CodeEntry) String
        'parse-file-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-file-entry (node)
            match (parse-struct-pairs node |FileEntry)
              (:err msg) (Result :err msg)
              (:ok pairs)
                let
                    empty-ns $ schema/empty-code-entry | $ []
                    init $ schema/FileEntry :ns empty-ns :defs ({}) :extra $ {}
                  foldl pairs (Result :ok init)
                    fn (acc pair)
                      fn-type $ Fn (Result schema/FileEntry String) (Tuple String CirruNode)
                        -> $ Result schema/FileEntry String
                      match acc
                        (:err msg) (Result :err msg)
                        (:ok file)
                          let[] (k v) pair $ match k
                            |:ns $ match (parse-code-entry v)
                              (:err msg) (Result :err msg)
                              (:ok ns-entry)
                                Result :ok $ assoc file :ns ns-entry
                            |:defs $ match (parse-code-map v)
                              (:err msg) (Result :err msg)
                              (:ok defs)
                                Result :ok $ assoc file :defs defs
                            _ $ Result :ok $ assoc file :extra
                              assoc (:extra file) k v
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result schema/FileEntry String
        'parse-file-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-file-map (node)
            match (parse-map-pairs node)
              (:err msg) (Result :err msg)
              (:ok pairs)
                foldl pairs
                  Result :ok $ assert-type ({}) (Map String schema/FileEntry)
                  fn (acc pair)
                    fn-type $ Fn
                      Result (Map String schema/FileEntry) String
                      Tuple String CirruNode
                      -> $ Result (Map String schema/FileEntry) String
                    match acc
                      (:err msg) (Result :err msg)
                      (:ok files)
                        let[] (raw-k v) pair $ match (parse-file-entry v)
                          (:err msg) (Result :err msg)
                          (:ok file)
                            Result :ok $ assoc files (decode-cirru-str raw-k) file
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result (Map String schema/FileEntry) String
        'parse-file-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-file-patch (node)
            match (parse-map-pairs node)
              (:err msg) (Result :err msg)
              (:ok pairs)
                let
                    init $ schema/FilePatch :ns None :removed-defs (#{}) :added-defs ({}) :changed-defs $ {}
                  foldl pairs (Result :ok init)
                    fn (acc pair)
                      fn-type $ Fn (Result schema/FilePatch String) (Tuple String CirruNode)
                        -> $ Result schema/FilePatch String
                      match acc
                        (:err msg) (Result :err msg)
                        (:ok fp)
                          let[] (k v) pair $ match k
                            |:ns $ match (parse-code-entry v)
                              (:err msg) (Result :err msg)
                              (:ok entry)
                                Result :ok $ assoc fp :ns $ Some entry
                            |:removed-defs $ match (parse-set-strings v)
                              (:err msg) (Result :err msg)
                              (:ok s)
                                Result :ok $ assoc fp :removed-defs s
                            |:added-defs $ match (parse-code-map v)
                              (:err msg) (Result :err msg)
                              (:ok m)
                                Result :ok $ assoc fp :added-defs m
                            |:changed-defs $ match (parse-code-map v)
                              (:err msg) (Result :err msg)
                              (:ok m)
                                Result :ok $ assoc fp :changed-defs m
                            _ $ Result :ok fp
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result schema/FilePatch String
        'parse-kv-pairs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-kv-pairs (items)
            foldl items
              Result :ok $ assert-type ([])
                List $ Tuple String CirruNode
              fn (acc item)
                fn-type $ Fn
                  Result
                    List $ Tuple String CirruNode
                    , String
                  , CirruNode $ ->
                    Result
                      List $ Tuple String CirruNode
                      , String
                match acc
                  (:err msg) (Result :err msg)
                  (:ok pairs)
                    match item
                      (String s)
                        Result :err $ str "|Expected key-value pair list, got leaf: " s
                      (List entry)
                        if
                          not= 2 $ count entry
                          Result :err "|Expected key-value pair of length 2"
                          match
                            .unwrap $ get entry 0
                            (List _) (Result :err "|Expected leaf key in key-value pair")
                            (String k)
                              Result :ok $ append pairs $ decode-map-as
                                [] k $ .unwrap $ get entry 1
                                Tuple String CirruNode
          :examples $ []
          :schema $ quote $ Fn (List CirruNode)
            -> $ Result
              List $ Tuple String CirruNode
              , String
        'parse-map-pairs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-map-pairs (node)
            match node
              (String s)
                Result :err $ str "|Expected map {}, got leaf: " s
              (List xs)
                match (first xs)
                  (:none) (Result :err "|Expected map {}, got empty list")
                  (:some head)
                    match head
                      (List _) (Result :err "|Expected map head {}")
                      (String tag)
                        if (= tag |{})
                          parse-kv-pairs $ rest xs
                          Result :err $ str "|Expected map head {}, got: " tag
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result
              List $ Tuple String CirruNode
              , String
        'parse-patch-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-patch-text (text)
            match (try-parse-cirru-list text)
              (:err msg) (Result :err msg)
              (:ok roots)
                match (first roots)
                  (:none) (Result :err "|Empty patch text")
                  (:some root)
                    match (parse-map-pairs root)
                      (:err msg) (Result :err msg)
                      (:ok pairs)
                        let
                            init $ schema/SnapshotPatch :removed (#{}) :added ({}) :changed $ {}
                          foldl pairs (Result :ok init)
                            fn (acc pair)
                              fn-type $ Fn (Result schema/SnapshotPatch String) (Tuple String CirruNode)
                                -> $ Result schema/SnapshotPatch String
                              match acc
                                (:err msg) (Result :err msg)
                                (:ok p)
                                  let[] (k v) pair $ match k
                                    |:removed $ match (parse-set-strings v)
                                      (:err msg) (Result :err msg)
                                      (:ok s)
                                        Result :ok $ assoc p :removed s
                                    |:added $ match (parse-file-map v)
                                      (:err msg) (Result :err msg)
                                      (:ok m)
                                        Result :ok $ assoc p :added m
                                    |:changed $ match (parse-map-pairs v)
                                      (:err msg) (Result :err msg)
                                      (:ok cpairs)
                                        let
                                            parsed $ foldl cpairs
                                              Result :ok $ assert-type ({}) (Map String schema/FilePatch)
                                              fn (cacc cpair)
                                                fn-type $ Fn
                                                  Result (Map String schema/FilePatch) String
                                                  Tuple String CirruNode
                                                  -> $ Result (Map String schema/FilePatch) String
                                                match cacc
                                                  (:err msg) (Result :err msg)
                                                  (:ok cm)
                                                    let[] (ck cv) cpair $ match (parse-file-patch cv)
                                                      (:err msg) (Result :err msg)
                                                      (:ok fp)
                                                        Result :ok $ assoc cm (decode-cirru-str ck) fp
                                          match parsed
                                            (:err msg) (Result :err msg)
                                            (:ok cm)
                                              Result :ok $ assoc p :changed cm
                                    _ $ Result :ok p
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result schema/SnapshotPatch String
        'parse-set-strings $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-set-strings (node)
            match node
              (String s)
                Result :err $ str "|Expected set #{}, got leaf: " s
              (List xs)
                match (first xs)
                  (:none) (Result :err "|Expected set #{}, got empty list")
                  (:some head)
                    match head
                      (List _) (Result :err "|Expected set head #{}")
                      (String h)
                        if (not= h |#{})
                          Result :err $ str "|Expected set head #{}, got: " h
                          foldl (rest xs)
                            Result :ok $ assert-type (#{}) (Set String)
                            fn (acc item)
                              fn-type $ Fn
                                Result (Set String) String
                                , CirruNode $ ->
                                  Result (Set String) String
                              match acc
                                (:err msg) (Result :err msg)
                                (:ok s)
                                  match item
                                    (List _) (Result :err "|Expected string leaf in set")
                                    (String tok)
                                      Result :ok $ include s $ decode-cirru-str tok
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result (Set String) String
        'parse-snapshot-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-snapshot-text (text)
            match (try-parse-cirru-list text)
              (:err msg) (Result :err msg)
              (:ok roots)
                match (first roots)
                  (:none) (Result :err "|Empty snapshot text")
                  (:some root)
                    match (parse-map-pairs root)
                      (:err msg) (Result :err msg)
                      (:ok pairs)
                        let
                            init $ schema/SnapshotData :package | :files ({}) :extra $ {}
                          foldl pairs (Result :ok init)
                            fn (acc pair)
                              fn-type $ Fn (Result schema/SnapshotData String) (Tuple String CirruNode)
                                -> $ Result schema/SnapshotData String
                              match acc
                                (:err msg) (Result :err msg)
                                (:ok snap)
                                  let[] (k v) pair $ match k
                                    |:package $ match v
                                      (String s)
                                        Result :ok $ assoc snap :package $ decode-cirru-str s
                                      (List _) (Result :err "|Expected string :package")
                                    |:files $ match (parse-file-map v)
                                      (:err msg) (Result :err msg)
                                      (:ok files)
                                        Result :ok $ assoc snap :files files
                                    _ $ Result :ok $ assoc snap :extra
                                      assoc (:extra snap) k v
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result schema/SnapshotData String
        'parse-struct-pairs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-struct-pairs (node expected-name)
            match node
              (String s)
                Result :err $ str "|Expected struct %{}, got leaf: " s
              (List xs)
                if
                  < (count xs) 2
                  Result :err "|Expected struct %{} with name"
                  let
                      head $ .unwrap $ get xs 0
                      sname $ .unwrap $ get xs 1
                    match head
                      (List _) (Result :err "|Expected %{} struct head")
                      (String h)
                        if (not= h |%{})
                          Result :err $ str "|Expected %{} struct head, got: " h
                          match sname
                            (List _) (Result :err "|Expected struct name leaf")
                            (String raw-name)
                              if
                                or
                                  = raw-name $ str |' expected-name
                                  = raw-name $ str |: expected-name
                                parse-kv-pairs $ slice xs 2
                                Result :err $ str "|Expected struct " expected-name "|, got: " raw-name
          :examples $ []
          :schema $ quote $ Fn CirruNode String
            -> $ Result
              List $ Tuple String CirruNode
              , String
        'serialize-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn serialize-patch (patch)
            format-cirru-doc $ encode-patch patch
          :examples $ []
          :schema $ quote $ Fn schema/SnapshotPatch (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.persistence
          :require $ app.schema :as schema
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'CodeEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CodeEntry (:doc String)
            :code $ List CirruNode
            :extra $ Map String CirruNode
          :examples $ []
          :schema $ quote StructDef
        'DefinitionPathPart $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DefinitionPathPart String Tag
          :examples $ []
          :schema $ quote UnionDef
        'EditorState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct EditorState
            :focus $ List Number
            :clipboard $ List CirruNode
            :def-path $ List app.schema/DefinitionPathPart
            :pointer Number
            :stack $ List $ List app.schema/DefinitionPathPart
            :picker-mode? Bool
          :examples $ []
          :schema $ quote StructDef
        'FileEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FileEntry (:ns app.schema/CodeEntry)
            :defs $ Map String app.schema/CodeEntry
            :extra $ Map String CirruNode
          :examples $ []
          :schema $ quote StructDef
        'FilePatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FilePatch
            :ns $ Option app.schema/CodeEntry
            :removed-defs $ Set String
            :added-defs $ Map String app.schema/CodeEntry
            :changed-defs $ Map String app.schema/CodeEntry
          :examples $ []
          :schema $ quote StructDef
        'KeyEvent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct KeyEvent (:key String) (:key-code Number) (:meta? Bool) (:ctrl? Bool) (:shift? Bool)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :doc "|Application actions used by UI callbacks. Dispatch also accepts legacy anonymous actions at the Phlox and Respo boundary."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :phlox-states (List phlox.schema/PhloxChildKey) phlox.schema/PhloxPropValue
            :ok
            :load-files app.schema/SnapshotData
            :files-synced $ Map String app.schema/FileEntry
            :router app.schema/RouterState
            :stack-pointer Number
            :pointer-down Number
            :pointer-up Number
            :pointer-shrink Number
            :call-cirru-edit cirru-editor.schema/EditOp
            :cirru-edit-node $ Tuple (List Number) calcit.core/CirruNode
            :def-path $ List app.schema/DefinitionPathPart
            :focus $ List Number
            :warn String
            :add-ns String
            :rm-ns String
            :add-def $ List String
            :rm-def $ List String
            :mv-ns $ List String
            :mv-def $ List String
            :picker-mode Bool
            :focus-or-pick $ List Number
            :deps-tree $ Map (List String)
              List $ Tuple String String Tag
            :effect-goto-def String
          :examples $ []
          :schema $ quote EnumDef
        'RouterState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RouterState (:name Tag)
            :data $ Option $ List String
          :examples $ []
          :schema $ quote StructDef
        'SnapshotData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SnapshotData (:package String)
            :files $ Map String app.schema/FileEntry
            :extra $ Map String CirruNode
          :examples $ []
          :schema $ quote StructDef
        'SnapshotPatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SnapshotPatch
            :removed $ Set String
            :added $ Map String app.schema/FileEntry
            :changed $ Map String app.schema/FilePatch
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:states respo.schema/States)
            :phlox-states $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
            :saved-files $ Map String app.schema/FileEntry
            :package String
            :files $ Map String app.schema/FileEntry
            :warning $ Option String
            :editor app.schema/EditorState
            :router app.schema/RouterState
            :deps-tree $ Option $ Map (List String)
              List $ Tuple String String Tag
          :examples $ []
          :schema $ quote StructDef
        'assoc-definition $ %{} 'CodeEntry
          :doc "|替换选定 CodeEntry，保留原 FileEntry Struct 的身份与额外字段；定义值检查为 Struct，文件/定义 Map 不重建整图或伪造闭合 schema。"
          :code $ quote $ defn assoc-definition (files path entry)
            match (get path 0)
              (:none) (raise "|Missing namespace in definition path")
              (:some p0)
                match p0
                  (Tag _) (raise "|Expected String namespace in definition path")
                  (String ns-name)
                    let
                        file $ .unwrap $ get files ns-name
                      match (get path 1)
                        (:none) (raise "|Missing section in definition path")
                        (:some p1)
                          match p1
                            (String _) (raise "|Expected Tag section in definition path")
                            (Tag kind)
                              match kind
                                :ns $ assoc files ns-name $ assoc file :ns entry
                                :defs $ match (get path 2)
                                  (:none) (raise "|Missing definition name in path")
                                  (:some p2)
                                    match p2
                                      (Tag _) (raise "|Expected String definition name in path")
                                      (String def-name)
                                        assoc files ns-name $ assoc file :defs $ assoc (:defs file) def-name entry
                                _ $ raise "|Unknown definition path kind"
          :examples $ []
          :schema $ quote $ Fn (Map String FileEntry) (List DefinitionPathPart) CodeEntry
            -> $ Map String FileEntry
        'code-at-focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn code-at-focus (node focus)
            match (first focus)
              (:none) (Some node)
              (:some index)
                let
                    child $ match node
                      (List children) (get children index)
                      (String token) (get token index)
                  match child
                    (:some value)
                      recur value $ rest focus
                    (:none) None
          :examples $ []
          :schema $ quote $ Fn CirruNode (List Number)
            -> $ Option CirruNode
          :tests $ [] $ %{} 'TestEntry (:name |preserves-nested-focus-and-missing-paths)
            :code $ quote $ let
                tree $ [] |root $ [] |nested |tail
              assert=
                Some $ [] |nested |tail
                code-at-focus tree $ [] 1
              assert= (Some |tail)
                code-at-focus tree $ [] 1 1
              assert= (Some |t)
                code-at-focus tree $ [] 1 1 0
              assert= None $ code-at-focus tree $ [] 1 2
            :tags $ #{} :unit
        'current-def-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn current-def-path (editor)
            .unwrap-or
              get (:stack editor) (:pointer editor)
              []
          :examples $ []
          :schema $ quote $ Fn EditorState
            -> $ List DefinitionPathPart
        'definition-at $ %{} 'CodeEntry
          :doc "|显式沿文件 Map 和 FileEntry Struct 读取 ns/defs 路径；只验证实际使用的节点，不对每次按键遍历整个文件图，也不让 get-in 跨 Struct。"
          :code $ quote $ defn definition-at (files path)
            match (get path 0)
              (:none) None
              (:some p0)
                match p0
                  (Tag _) None
                  (String ns-name)
                    match (get files ns-name)
                      (:none) None
                      (:some file)
                        match (get path 1)
                          (:none) None
                          (:some p1)
                            match p1
                              (String _) None
                              (Tag kind)
                                match kind
                                  :ns $ Some $ :ns file
                                  :defs $ match (get path 2)
                                    (:none) None
                                    (:some p2)
                                      match p2
                                        (Tag _) None
                                        (String def-name)
                                          get (:defs file) def-name
                                  _ None
          :examples $ []
          :schema $ quote $ Fn (Map String FileEntry) (List DefinitionPathPart)
            -> $ Option CodeEntry
        'dissoc-definition $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dissoc-definition (files path)
            match (get path 0)
              (:none) (raise "|Missing namespace in definition path")
              (:some p0)
                match p0
                  (Tag _) (raise "|Expected String namespace in definition path")
                  (String ns-name)
                    let
                        file $ .unwrap $ get files ns-name
                      match (get path 1)
                        (:none) (raise "|Missing section in definition path")
                        (:some p1)
                          match p1
                            (String _) (raise "|Expected Tag section in definition path")
                            (Tag kind)
                              match kind
                                :defs $ match (get path 2)
                                  (:none) (raise "|Missing definition name in path")
                                  (:some p2)
                                    match p2
                                      (Tag _) (raise "|Expected String definition name in path")
                                      (String def-name)
                                        assoc files ns-name $ assoc file :defs $ dissoc (:defs file) def-name
                                _ $ raise "|Unknown definition path kind"
          :examples $ []
          :schema $ quote $ Fn (Map String FileEntry) (List DefinitionPathPart)
            -> $ Map String FileEntry
        'empty-code-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn empty-code-entry (doc code)
            CodeEntry :doc doc :code code :extra $ {}
          :examples $ []
          :schema $ quote $ Fn String (List CirruNode) (-> CodeEntry)
        'empty-file-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn empty-file-entry (ns-entry defs)
            FileEntry :ns ns-entry :defs defs :extra $ {}
          :examples $ []
          :schema $ quote $ Fn CodeEntry (Map String CodeEntry) (-> FileEntry)
        'entry-tree $ %{} 'CodeEntry
          :doc "|读取载入转换后的 quote Enum 树。Struct 字段显式读取，不让 get-in 跨 Struct，也不吞掉缺失或错误的代码载荷。"
          :code $ quote $ defn entry-tree (entry) (:code entry)
          :examples $ []
          :schema $ quote $ Fn CodeEntry
            -> $ List CirruNode
        'inline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro inline (path)
            read-file $ str |data/ path
          :examples $ []
          :schema $ quote $ Macro (Expr String)
            -> $ Expr String
            :capabilities :fs-read
        'map-field $ %{} 'CodeEntry
          :doc "|Read an optional Map field and preserve the value type."
          :code $ quote $ defn map-field (data key) (get data key)
          :examples $ []
          :schema $ quote $ Fn (Map K V) K
            -> $ Option V
            :generics K V
        'path-part-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn path-part-string (part)
            match part
              (String s) s
              (Tag t) (str t)
          :examples $ []
          :schema $ quote $ Fn DefinitionPathPart (-> String)
        'rename-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rename-entry (entry name)
            let
                tree $ :code entry
              match (get tree 1)
                (:none) (raise "|Expected a named Snapshot code entry")
                (:some first-arg)
                  match first-arg
                    (String _)
                      assoc entry :code $ assoc tree 1 name
                    (List _) (raise "|Expected a named Snapshot code entry")
          :examples $ []
          :schema $ quote $ Fn CodeEntry String (-> CodeEntry)
        'replace-node-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replace-node-op (focus node)
            Op :cirru-edit-node $ decode-map-as ([] focus node)
              Tuple (List Number) calcit.core/CirruNode
          :examples $ []
          :schema $ quote $ Fn (List Number) CirruNode (-> Op)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            let
                files $ assert-type ({}) (Map String FileEntry)
                states $ assert-type ({}) respo.schema/States
                phlox-states $ assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
                empty-focus $ assert-type ([]) (List Number)
                empty-clip $ assert-type ([]) (List CirruNode)
                empty-path $ assert-type ([]) (List DefinitionPathPart)
                empty-stack $ assert-type ([])
                  List $ List DefinitionPathPart
                editor $ EditorState :focus empty-focus :clipboard empty-clip :def-path empty-path :pointer 0 :stack empty-stack :picker-mode? false
                router $ RouterState :name :editor :data None
              Store :states states :phlox-states phlox-states :saved-files files :package | :files files :warning None :editor editor :router router :deps-tree None
          :examples $ []
          :schema $ quote Store
        'update-token-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-token-op (focus token)
            cirru-editor.schema/EditOp :update-token $ decode-map-as ([] focus token)
              Tuple (List Number) String
          :examples $ []
          :schema $ quote $ Fn (List Number) String (-> cirru-editor.schema/EditOp)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*app-server $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *app-server None
          :examples $ []
          :schema $ quote $ Ref (Option FfiTask)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (println "|start web server") (start-server!)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-request $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-request (req)
            let
                url $ :url req
                method $ :method req
                request-body $ .unwrap-or (:body req) |
              match url
                |/compact-data $ let
                    content $ read-file |calcit.cirru
                  http.core/Response :code 200 :headers cors-headers :body content
                |/compact-inc $ match method
                  :PUT $ let
                      body request-body
                      new-compact-text $ patch-compact-data (read-file |calcit.cirru) body
                    write-file |calcit.cirru new-compact-text
                    write-file |.calcit-inc.cirru body
                    println "|wrote to" |.calcit-inc.cirru |and |calcit.cirru
                    http.core/Response :code 200 :headers cors-headers :body $ format-cirru-edn $ {} (:ok? true) (:data |wrote)
                  :OPTIONS $ http.core/Response :code 200 :headers cors-headers :body |OK
                  _ $ do (println "|Unknown method" method)
                    http.core/Response :code 400 :headers cors-headers :body $ format-cirru-edn $ {} (:ok? false)
                      :message $ str "|Unknown method " method
                _ $ do (eprintln "|unknown url" url)
                  http.core/Response :code 404 :headers ({}) :body $ str "|unkown url " url
          :examples $ []
          :schema $ quote $ Fn http.core/Request (-> http.core/Response) (:features :io)
        'patch-compact-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn patch-compact-data (snapshot-text patch-text)
            match (persistence/apply-patch-text snapshot-text patch-text)
              (:ok updated) updated
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn String String (-> String)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println |reload...)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'start-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn start-server! ()
            reset! *app-server $ Some $ serve-http-typed!
              Some $ decode-map-as
                {} (:port 6101) (:host |0.0.0.0)
                Map Tag http.core/ServerOptionValue
              fn (req) (on-request req)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require
            http.core :refer $ serve-http-typed!
            app.config :refer $ cors-headers
            app.persistence :as persistence
    'app.style $ %{} 'FileEntry
      :defs $ {} $ 'css-hover-entry
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-hover-entry
            {}
              |$0 $ {} (:cursor :pointer) (:font-family ui/font-code) (:cursor :pointer) (:line-height |2) (:padding "|0 8px")
              |$0:hover $ {} $ :background-color (hsl 0 0 100)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require
            respo.css :refer $ defstyle
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'apply-cirru-edit $ %{} 'CodeEntry
          :doc "|对选定定义应用单个 Cirru editor Enum；只检查选定文件/定义，保留 Struct 元数据，回写实际树、焦点、剪贴板和 warning。"
          :code $ quote $ defn apply-cirru-edit (store operation)
            let
                editor $ :editor store
                path $ schema/current-def-path editor
                files $ :files store
                selected $ if (empty? path) None $ schema/definition-at files path
              match selected
                (:none)
                  assoc store :warning $ Some $ str "|target not found at: " path
                (:some entry)
                  let
                      previous-focus $ :focus editor
                      snapshot $ assert-type
                        {}
                          :tree $ cirru->state $ :code entry
                          :clipboard $ cirru->state $ :clipboard editor
                          :focus $ map previous-focus $ fn (n) (assert-type n respo.schema/StateValue)
                        , cirru-schema/Store
                      result $ edit-typed snapshot operation
                      tree $ match (get result :tree)
                        (:some v) (state->cirru-list v)
                        (:none) (:code entry)
                      focus $ match (get result :focus)
                        (:some v) (state->focus v previous-focus)
                        (:none) previous-focus
                      clipboard $ match (get result :clipboard)
                        (:some v) (state->cirru-list v)
                        (:none) ([])
                      warning $ match (get result :warning)
                        (:some v)
                          match v
                            (String s)
                              if (empty? s) None $ Some s
                            _ None
                        (:none) None
                      next-entry $ assoc entry :code tree
                    -> store
                      assoc :files $ schema/assoc-definition files path next-entry
                      assoc :editor $ -> editor (assoc :focus focus) (assoc :clipboard clipboard)
                      assoc :warning warning
          :examples $ []
          :schema $ quote $ Fn schema/Store cirru-schema/EditOp (-> schema/Store)
          :tests $ [] $ %{} 'TestEntry
            :name |edits-copy-and-node-replacement-preserve-metadata
            :code $ quote $ let
                loaded $ app.fetch/transform-cirru-quoted "|{} $ :files $ {}\n  |app.demo $ %{} :FileEntry (:extra |file-kept)\n    :ns $ %{} :CodeEntry (:doc |namespace)\n      :code $ quote $ ns app.demo\n    :defs $ {}\n      |main $ %{} :CodeEntry (:doc |kept-doc) (:schema 'String) (:tests $ [] |kept-test)\n        :code $ quote $ defn main () (println |old)"
                path $ assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
                initial $ -> schema/store
                  assoc :files $ :files loaded
                  assoc :editor $ schema/EditorState :pointer 0 :stack ([] path) :focus ([] 3 1) :clipboard ([]) :def-path ([]) :picker-mode? false
                edited $ updater initial $ schema/Op :call-cirru-edit
                  schema/update-token-op ([] 3 1) ||new
                copied $ updater edited $ schema/Op :call-cirru-edit
                  cirru-editor.schema/EditOp :command-copy $ [] 3
                replaced $ updater copied $ schema/replace-node-op ([] 3 1) ||again
                files $ :files replaced
                entry $ .unwrap $ schema/definition-at files path
              assert=
                Some $ assert-type ||again CirruNode
                schema/code-at-focus (:code entry) ([] 3 1)
              assert= |kept-doc $ :doc entry
              assert=
                Some $ assert-type |'String CirruNode
                get (:extra entry) |:schema
              assert=
                Some $ assert-type ([] |[] ||kept-test) CirruNode
                get (:extra entry) |:tests
              assert= ([] |println ||new)
                :clipboard $ :editor replaced
              assert=
                Some $ assert-type ||file-kept CirruNode
                get
                  :extra $ .unwrap $ get files |app.demo
                  , |:extra
        'cirru->state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn cirru->state (node)
            match node
              (String s) s
              (List xs) (map xs cirru->state)
          :examples $ []
          :schema $ quote $ Fn CirruNode (-> respo.schema/StateValue)
        'replace-node $ %{} 'CodeEntry
          :doc "|按 Number 游标替换选定代码节点，经显式 Struct 寻址回写；不会将路径穿过 Struct 或丢弃定义的 schema/tests 等字段。"
          :code $ quote $ defn replace-node (store focus code)
            when (empty? focus)
              match code
                (String _token)
                  raise "|The definition code root must remain an expression List"
                (List _expression) &unit
            let
                editor $ :editor store
                path $ schema/current-def-path editor
                files $ :files store
                selected $ if (empty? path) None $ schema/definition-at files path
              match selected
                (:none)
                  assoc store :warning $ Some $ str "|target not found at: " path
                (:some entry)
                  let
                      next-tree $ cirru-editor.schema/replace-node-at-path (:code entry) focus code
                      next-list $ match next-tree
                        (List xs) xs
                        (String s)
                          raise "|The definition code root must remain an expression List"
                      next-entry $ assoc entry :code next-list
                    assoc store :files $ schema/assoc-definition files path next-entry
          :examples $ []
          :schema $ quote $ Fn schema/Store (List Number) CirruNode (-> schema/Store)
        'state->cirru $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn state->cirru (val)
            match val
              (String s) s
              (List xs) (map xs state->cirru)
              _ |
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (-> CirruNode)
        'state->cirru-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn state->cirru-list (val)
            match val
              (List xs) (map xs state->cirru)
              _ $ []
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue
            -> $ List CirruNode
        'state->focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn state->focus (val fallback)
            match val
              (List xs)
                foldl xs
                  assert-type ([]) (List Number)
                  fn (acc item)
                    fn-type $ Fn (List Number) respo.schema/StateValue $ -> (List Number)
                    match item
                      (Number n) (append acc n)
                      _ acc
              _ fallback
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (List Number)
            -> $ List Number
        'update-respo-states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-respo-states (states cursor new-state)
            match (first cursor)
              (:none) (assoc states :data new-state)
              (:some key)
                let
                    k $ match key
                      (Tag t) (assert-type t respo.schema/StateValue)
                      (String s) (assert-type s respo.schema/StateValue)
                      (Number n) (assert-type n respo.schema/StateValue)
                    branch $ match (get states k)
                      (:some v)
                        match v
                          (Map m) m
                          _ $ assert-type ({}) respo.schema/States
                      (:none)
                        assert-type ({}) respo.schema/States
                  assoc states k $ update-respo-states branch (rest cursor) new-state
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (List respo.schema/CoordKey) respo.schema/StateValue (-> respo.schema/States)
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op)
            match op
              (:states cursor s)
                assoc store :states $ update-respo-states (:states store) cursor s
              (:phlox-states cursor data)
                let
                    wrapper $ assoc
                      assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
                      , :states $ :phlox-states store
                    updated $ phlox-cursor/update-states wrapper cursor data
                  assoc store :phlox-states $ phlox-util/prop-map-or updated :states $ {}
              (:load-files data)
                -> store
                  assoc :package $ :package data
                  assoc :files $ :files data
                  assoc :saved-files $ :files data
              (:files-synced files) (assoc store :saved-files files)
              (:router r) (assoc store :router r)
              (:stack-pointer p)
                assoc store :editor $ assoc (:editor store) :pointer p
              (:pointer-down index)
                let
                    editor $ :editor store
                    stack $ :stack editor
                    pointer $ :pointer editor
                  if
                    >= index $ dec $ count stack
                    , store $ assoc store :editor $ assoc editor :pointer (inc pointer)
              (:pointer-up index)
                let
                    editor $ :editor store
                    pointer $ :pointer editor
                  if (= 0 index) store $ assoc store :editor $ assoc editor :pointer (dec pointer)
              (:pointer-shrink index)
                let
                    editor $ :editor store
                    stack $ :stack editor
                    pointer $ :pointer editor
                  if (contains? stack index)
                    let
                        next-stack $ dissoc stack index
                        next-pointer $ .unwrap $ max
                          [] 0 $ .unwrap $ min
                            []
                              dec $ count next-stack
                              if (<= index pointer) (dec pointer) pointer
                      assoc store :editor $ -> editor (assoc :stack next-stack) (assoc :pointer next-pointer)
                    , store
              (:call-cirru-edit edit-op) (apply-cirru-edit store edit-op)
              (:cirru-edit-node pair)
                let[] (focus code) pair $ replace-node store focus code
              (:def-path path)
                let
                    editor $ :editor store
                    pointer $ :pointer editor
                    stack $ :stack editor
                    next-pointer $ inc pointer
                    next-editor $ if
                      and (contains? stack next-pointer)
                        match (get stack next-pointer)
                          (:some existing) (= path existing)
                          (:none) false
                      assoc editor :pointer next-pointer
                      -> editor
                        assoc :pointer $ if (empty? stack) 0 next-pointer
                        assoc :stack $ if (empty? stack) ([] path) (&list:assoc-after stack pointer path)
                  -> store
                    assoc :router $ schema/RouterState :name :editor :data None
                    assoc :editor next-editor
              (:focus next-focus)
                assoc store :editor $ assoc (:editor store) :focus next-focus
              (:warn msg)
                assoc store :warning $ Some msg
              (:ok) (assoc store :warning None)
              (:add-ns name)
                let
                    files $ :files store
                  if (contains? files name)
                    assoc store :warning $ Some $ str "|namespace already exists: " name
                    assoc store :files $ assoc files name $ schema/empty-file-entry
                      schema/empty-code-entry | $ [] |ns name
                      {}
              (:rm-ns name)
                assoc store :files $ dissoc (:files store) name
              (:add-def names)
                let
                    ns-name $ .unwrap $ get names 0
                    name $ .unwrap $ get names 1
                    path $ assert-type ([] ns-name :defs name) (List schema/DefinitionPathPart)
                    ns-path $ assert-type ([] ns-name :ns) (List schema/DefinitionPathPart)
                    files $ :files store
                  if
                    .some? $ schema/definition-at files ns-path
                    if
                      .some? $ schema/definition-at files path
                      , store $ assoc store :files $ schema/assoc-definition files path
                        schema/empty-code-entry | $ [] |defn name $ []
                    , store
              (:rm-def names)
                let
                    path $ assert-type
                      []
                        .unwrap $ get names 0
                        , :defs $ .unwrap $ get names 1
                      List schema/DefinitionPathPart
                  assoc store :files $ schema/dissoc-definition (:files store) path
              (:mv-ns names)
                let
                    from $ .unwrap $ get names 0
                    to $ .unwrap $ get names 1
                    files $ :files store
                  if (= from to) store $ match (get files from)
                    (:none)
                      assoc store :warning $ Some $ str "|unknown ns: " from
                    (:some file)
                      if (contains? files to)
                        assoc store :warning $ Some $ str "|namespace already exists: " to
                        let
                            renamed $ schema/rename-entry (:ns file) to
                          assoc store :files $ assoc (dissoc files from) to $ assoc file :ns renamed
              (:mv-def names)
                let
                    from $ split
                      .unwrap $ get names 0
                      , |/
                    to $ split
                      .unwrap $ get names 1
                      , |/
                    from-path $ assert-type
                      []
                        .unwrap $ get from 0
                        , :defs $ .unwrap $ get from 1
                      List schema/DefinitionPathPart
                    to-path $ assert-type
                      []
                        .unwrap $ get to 0
                        , :defs $ .unwrap $ get to 1
                      List schema/DefinitionPathPart
                    to-ns-path $ assert-type
                      []
                        .unwrap $ get to 0
                        , :ns
                      List schema/DefinitionPathPart
                    files $ :files store
                  if (= from-path to-path) store $ match (schema/definition-at files from-path)
                    (:none)
                      assoc store :warning $ Some "|unknown source definition"
                    (:some entry)
                      if-not
                        .some? $ schema/definition-at files to-ns-path
                        assoc store :warning $ Some "|unknown target namespace"
                        if
                          .some? $ schema/definition-at files to-path
                          assoc store :warning $ Some "|target definition already exists"
                          let
                              renamed $ schema/rename-entry entry $ .unwrap (get to 1)
                              removed $ schema/dissoc-definition files from-path
                            -> store
                              assoc :files $ schema/assoc-definition removed to-path renamed
                              assoc :warning None
              (:picker-mode flag)
                assoc store :editor $ assoc (:editor store) :picker-mode? flag
              (:focus-or-pick picked)
                let
                    editor $ :editor store
                  if (:picker-mode? editor)
                    let
                        path $ schema/current-def-path editor
                        files $ :files store
                      match
                        if (empty? path) None $ schema/definition-at files path
                        (:none)
                          assoc store :warning $ Some "|target definition not found"
                        (:some entry)
                          match
                            schema/code-at-focus (:code entry) picked
                            (:none)
                              assoc store :warning $ Some "|target node not found"
                            (:some item)
                              let
                                  changed $ replace-node store (:focus editor) item
                                assoc changed :editor $ assoc (:editor changed) :picker-mode? false
                    assoc store :editor $ assoc editor :focus picked
              (:deps-tree tree)
                assoc store :deps-tree $ Some tree
              (:effect-goto-def _token) store
          :examples $ []
          :schema $ quote $ Fn schema/Store schema/Op (-> schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |mutations-preserve-metadata-and-history)
            :code $ quote $ let
                loaded $ app.fetch/transform-cirru-quoted "|{} $ :files $ {}\n  |app.demo $ %{} :FileEntry (:extra |kept-file)\n    :ns $ %{} :CodeEntry (:doc |namespace)\n      :code $ quote $ ns app.demo\n    :defs $ {}\n      |main $ %{} :CodeEntry (:doc |kept-doc) (:schema 'String) (:tests $ [] |kept-test)\n        :code $ quote $ defn main () (println |old)"
                initial $ assoc schema/store :files $ :files loaded
                created $ updater initial $ schema/Op :add-ns |app.other
                added $ updater created $ schema/Op :add-def ([] |app.other |temporary)
                moved $ updater added $ schema/Op :mv-def ([] |app.demo/main |app.other/moved)
                renamed $ updater moved $ schema/Op :mv-ns ([] |app.other |app.renamed)
                files $ :files renamed
                entry $ .unwrap $ schema/definition-at files
                  assert-type ([] |app.renamed :defs |moved) (List schema/DefinitionPathPart)
                removed $ updater renamed $ schema/Op :rm-def ([] |app.renamed |temporary)
                duplicate $ updater removed $ schema/Op :add-ns |app.renamed
                deleted $ updater removed $ schema/Op :rm-ns |app.renamed
                a $ assert-type ([] |app.demo :defs |a) (List schema/DefinitionPathPart)
                b $ assert-type ([] |app.demo :defs |b) (List schema/DefinitionPathPart)
                c $ assert-type ([] |app.demo :defs |c) (List schema/DefinitionPathPart)
                nav-a $ updater initial $ schema/Op :def-path a
                nav-b $ updater nav-a $ schema/Op :def-path b
                nav-c $ updater nav-b $ schema/Op :def-path c
                pointer $ updater nav-c $ schema/Op :stack-pointer 0
                future-closed $ updater pointer $ schema/Op :pointer-shrink 2
                current-closed $ updater future-closed $ schema/Op :pointer-shrink 0
                state-updated $ updater current-closed $ schema/Op :states
                  assert-type ([] :editor 0 :drag) (List respo.schema/CoordKey)
                  assert-type
                    {} $ :active? true
                    , respo.schema/StateValue
                selected $ updater initial $ schema/Op :def-path
                  assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
                focused $ updater selected $ schema/Op :focus ([] 3 1)
                picking $ updater focused $ schema/Op :picker-mode true
                picked $ updater picking $ schema/Op :focus-or-pick ([] 3)
                picked-entry $ .unwrap $ schema/definition-at (:files picked)
                  assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
              assert= None $ schema/definition-at files $ assert-type ([] |app.demo :defs |main) (List schema/DefinitionPathPart)
              assert=
                Some $ assert-type |moved CirruNode
                get (:code entry) 1
              assert= |kept-doc $ :doc entry
              assert=
                Some $ assert-type |'String CirruNode
                get (:extra entry) |:schema
              assert=
                Some $ assert-type ([] |[] ||kept-test) CirruNode
                get (:extra entry) |:tests
              assert=
                Some $ assert-type |app.renamed CirruNode
                get
                  :code $ .unwrap $ schema/definition-at files
                    assert-type ([] |app.renamed :ns) (List schema/DefinitionPathPart)
                  , 1
              assert= None $ schema/definition-at (:files removed)
                assert-type ([] |app.renamed :defs |temporary) (List schema/DefinitionPathPart)
              assert= (:files removed) (:files duplicate)
              assert= None $ schema/definition-at (:files deleted)
                assert-type ([] |app.renamed :ns) (List schema/DefinitionPathPart)
              assert=
                Some $ assert-type ||kept-file CirruNode
                get
                  :extra $ .unwrap $ get (:files deleted) |app.demo
                  , |:extra
              assert= 0 $ :pointer $ :editor future-closed
              assert= ([] a b)
                :stack $ :editor future-closed
              assert= 0 $ :pointer $ :editor current-closed
              assert= ([] b)
                :stack $ :editor current-closed
              let
                  s0 $ :states state-updated
                  b1 $ match
                    .unwrap $ get s0 :editor
                    (Map m) m
                    _ $ {}
                  b2 $ match
                    .unwrap $ get b1 0
                    (Map m) m
                    _ $ {}
                  b3 $ match
                    .unwrap $ get b2 :drag
                    (Map m) m
                    _ $ {}
                  d $ match
                    .unwrap $ get b3 :data
                    (Map m) m
                    _ $ {}
                assert=
                  Some $ assert-type true respo.schema/StateValue
                  get d :active?
              assert=
                Some $ assert-type |println CirruNode
                schema/code-at-focus (:code picked-entry) ([] 3 1 0)
              assert= false $ :picker-mode? $ :editor picked
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (phlox.cursor :as phlox-cursor) (phlox.util :as phlox-util) (phlox.schema :as phlox-schema) (respo.schema :as respo-schema)
            cirru-editor.core :refer $ edit-typed
            cirru-editor.schema :as cirru-schema
            app.schema :as schema

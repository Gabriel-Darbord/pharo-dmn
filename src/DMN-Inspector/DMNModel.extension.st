Extension { #name : 'DMNModel' }

{ #category : '*DMN-Inspector' }
DMNModel >> inspectionGraph: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Graph'>
	^ (aBuilder instantiate: SpRoassalInspectorPresenter)
		  canvas: (DMNGraph of: self) canvas;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNModel >> inspectionProblems: aBuilder [

	<inspectorPresentationOrder: 20 title: 'Problems'>
	^ aBuilder newList
		  items: self problems;
		  yourself
]

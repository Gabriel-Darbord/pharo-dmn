Extension { #name : 'DMNModel' }

{ #category : '*DMN-Inspector' }
DMNModel >> inspectionFaults: aBuilder [

	<inspectorPresentationOrder: 21 title: 'Faults'>
	^ aBuilder newTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Table' evaluated: [ :each | each table path ]);
		  addColumn: (SpStringTableColumn title: 'Fault' evaluated: [ :each | each text ]);
		  items: self faults;
		  yourself
]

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

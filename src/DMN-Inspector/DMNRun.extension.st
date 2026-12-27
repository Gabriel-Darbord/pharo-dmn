Extension { #name : 'DMNRun' }

{ #category : '*DMN-Inspector' }
DMNRun >> inspectionGraph: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Graph'>
	^ (aBuilder instantiate: SpRoassalInspectorPresenter)
		  canvas: (DMNGraph ofRun: self) canvas;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNRun >> inspectionProblems: aBuilder [

	<inspectorPresentationOrder: 30 title: 'Problems'>
	^ aBuilder newList
		  items: problems;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNRun >> inspectionTables: aBuilder [

	<inspectorPresentationOrder: 20 title: 'Tables'>
	^ aBuilder newTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Table' evaluated: [ :each | each table path ]);
		  addColumn: (SpStringTableColumn
				   title: 'Rules that match'
				   evaluated: [ :each | ', ' join: (each matchedNumbers collect: [ :number | number asString ]) ]);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | FEELType shortTextOf: each value ]);
		  items: tables;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNRun >> inspectionValues: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Values'>
	^ aBuilder newTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Name' evaluated: [ :each | each name ]);
		  addColumn: (SpStringTableColumn title: 'Kind' evaluated: [ :each | each node kind ]);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | each graphText ]);
		  items: (model nodes collect: [ :each | self resultOfNode: each ]);
		  yourself
]

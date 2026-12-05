Extension { #name : 'HashedCollection' }

{ #category : '*SSW ReStore Write Barrier' }
HashedCollection >> isDBImmutable: aBoolean proxy: aDBProxy [

	super isDBImmutable: aBoolean proxy: aDBProxy.
	array
		isImmutable: aBoolean;
		dbImmutabilityHandler: aDBProxy
]

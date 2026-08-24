import { useState, useEffect } from 'react'

type HealthResponse = {
  status: string
}

function App() {
  const [health, setHealth] = useState<HealthResponse | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    fetch(`${import.meta.env.VITE_API_URL}/health`)
      .then((res) => {
        // TODO: si res.ok es false, lanza un Error con res.status
        return res.json()
      })
      .then((data: HealthResponse) => setHealth(data))
      .catch((err) => setError(err.message))
  }, [])   // <- array vacío: se ejecuta una sola vez, al montar

  return (
    <div>
      <h1>TaskFlow</h1>
      {/* TODO: renderiza tres casos — error, cargando (health === null), y ok */}
    </div>
  )
}

export default App
import { useAuth } from './contexts/AuthContext'
import Login from './pages/Login'
import AdminApp from './pages/admin/AdminApp'
import TeacherApp from './pages/teacher/TeacherApp'
import ParentApp from './pages/parent/ParentApp'

function Pending() {
  const { profile, signOut } = useAuth()
  return (
    <div style={{ width:'100%', maxWidth:430, height:'100vh', background:'var(--navy)', display:'flex', flexDirection:'column', alignItems:'center', justifyContent:'center', padding:28, textAlign:'center' }}>
      <div style={{ fontSize:56, marginBottom:20 }}>⏳</div>
      <div style={{ fontFamily:"'Fraunces',serif", fontSize:24, fontWeight:700, color:'white', marginBottom:8 }}>Account Under Review</div>
      <div style={{ fontSize:14, color:'rgba(255,255,255,.6)', lineHeight:1.6, marginBottom:32 }}>
        Hi {profile?.full_name}!<br/>Your account is pending approval from the school admin. You'll get access once approved.
      </div>
      <button style={{ background:'rgba(255,255,255,.1)', border:'1px solid rgba(255,255,255,.2)', color:'white', padding:'10px 24px', borderRadius:10, fontFamily:'inherit', fontSize:13, fontWeight:700, cursor:'pointer' }} onClick={signOut}>Sign Out</button>
    </div>
  )
}

function Loading() {
  return (
    <div style={{ width:'100%', maxWidth:430, height:'100vh', background:'var(--navy)', display:'flex', flexDirection:'column', alignItems:'center', justifyContent:'center' }}>
      <div style={{ width:72, height:72, background:'var(--blue)', borderRadius:20, display:'inline-flex', alignItems:'center', justifyContent:'center', fontFamily:"'Fraunces',serif", fontSize:28, color:'white', fontWeight:700, marginBottom:20 }}>S1</div>
      <div style={{ color:'rgba(255,255,255,.5)', fontSize:13 }}>Loading School1…</div>
    </div>
  )
}

export default function App() {
  const { user, profile, loading } = useAuth()
  if (loading) return <Loading />
  if (!user || !profile) return <Login />
  if (!profile.is_approved) return <Pending />
  if (profile.role === 'admin') return <AdminApp />
  if (profile.role === 'teacher') return <TeacherApp />
  if (profile.role === 'parent') return <ParentApp />
  return <Login />
}
